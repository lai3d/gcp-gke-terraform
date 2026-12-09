# GKE on GCP with Terraform

**English** | [简体中文](README.zh-CN.md)

[![terraform](https://github.com/lai3d/gcp-gke-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/lai3d/gcp-gke-terraform/actions/workflows/terraform.yml)

Terraform config for a regional GKE Standard cluster:

- Custom VPC + subnet with secondary ranges (VPC-native)
- Private nodes + Cloud NAT
- Dedicated least-privilege node service account
- Workload Identity enabled
- GKE Dataplane V2 (managed Cilium/eBPF) with built-in NetworkPolicy
- Autoscaling node pool (separately managed)

Sibling repos: [azure-aks-terraform](https://github.com/lai3d/azure-aks-terraform) (AKS) · [aws-eks-terraform](https://github.com/lai3d/aws-eks-terraform) (EKS) · [alicloud-ack-terraform](https://github.com/lai3d/alicloud-ack-terraform) (ACK) · [tencentcloud-tke-terraform](https://github.com/lai3d/tencentcloud-tke-terraform) (TKE) · [digitalocean-doks-terraform](https://github.com/lai3d/digitalocean-doks-terraform) (DOKS) · [oci-oke-terraform](https://github.com/lai3d/oci-oke-terraform) (OKE) · [kubeadm-on-aws](https://github.com/lai3d/kubeadm-on-aws) (self-managed, no EKS).

## Layout

```
bootstrap/   # one-time: enables APIs, creates the GCS state bucket (local state)
terraform/   # the GKE cluster (state stored in the GCS bucket)
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [gcloud CLI](https://cloud.google.com/sdk/docs/install)
- kubectl + `gke-gcloud-auth-plugin` (`gcloud components install kubectl gke-gcloud-auth-plugin`)

```bash
gcloud auth application-default login
```

## 1. Bootstrap (once per project)

Enables the required APIs and creates a versioned, private GCS bucket for state.

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # set project_id
terraform init
terraform apply
terraform output -raw backend_hcl > ../terraform/backend.hcl
```

The bootstrap state is local (`bootstrap/terraform.tfstate`, git-ignored). Back it
up, or move it into the bucket afterwards by adding
`backend "gcs" { bucket = "<bucket>"  prefix = "bootstrap" }` to
`bootstrap/versions.tf` and running `terraform init -migrate-state`.

The bucket has `prevent_destroy = true`; remove that before destroying it.

## 2. Cluster

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set project_id
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

Then connect:

```bash
$(terraform output -raw get_credentials)
kubectl get nodes
```

## Networking

The cluster uses **GKE Dataplane V2** (`datapath_provider = "ADVANCED_DATAPATH"`),
Google's managed Cilium-based eBPF dataplane. Kubernetes NetworkPolicy is enforced
out of the box; no Calico or self-managed Cilium needed.

> `datapath_provider` can only be set at creation — changing it recreates the cluster.

Set `enable_dpv2_observability = true` to turn on Dataplane V2 observability
(Hubble metrics + Hubble Relay). Then use the Hubble CLI via
`kubectl -n gke-managed-dpv2-observability port-forward ...` or Cloud Monitoring.

## Storage

The Compute Engine Persistent Disk CSI driver is on by default and provides the
`standard-rwo` (pd-balanced, default), `premium-rwo` (pd-ssd) and `standard`
(pd-standard) StorageClasses — all ReadWriteOnce.

Optional add-ons (off by default), toggled in `terraform.tfvars`:

| Variable | Driver | Use case |
|---|---|---|
| `enable_filestore_csi` | Filestore CSI | ReadWriteMany NFS volumes (min 1 TiB; enable `file.googleapis.com` first) |
| `enable_gcs_fuse_csi` | Cloud Storage FUSE CSI | Mount GCS buckets as volumes (uses Workload Identity for bucket access) |

## Teardown

```bash
terraform destroy
```

> Note: by default the cluster is regional and runs nodes in 3 zones, so `min_nodes = 1`
> means 3 nodes total. Set `location = "asia-southeast1-a"` for a cheaper zonal cluster.
