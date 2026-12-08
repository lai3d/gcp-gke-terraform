# GKE on GCP with Terraform

Terraform config for a regional GKE Standard cluster:

- Custom VPC + subnet with secondary ranges (VPC-native)
- Private nodes + Cloud NAT
- Dedicated least-privilege node service account
- Workload Identity enabled
- Autoscaling node pool (separately managed)

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [gcloud CLI](https://cloud.google.com/sdk/docs/install)

```bash
gcloud auth application-default login
gcloud services enable container.googleapis.com compute.googleapis.com --project YOUR_PROJECT
```

## Usage

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # edit project_id
terraform init
terraform plan
terraform apply
```

Then connect:

```bash
$(terraform output -raw get_credentials)
kubectl get nodes
```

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

> Note: a regional cluster runs nodes in 3 zones, so `min_nodes = 1` means 3 nodes total.
