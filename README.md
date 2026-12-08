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

## Teardown

```bash
terraform destroy
```

> Note: a regional cluster runs nodes in 3 zones, so `min_nodes = 1` means 3 nodes total.
