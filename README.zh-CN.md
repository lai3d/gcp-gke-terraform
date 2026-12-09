# GKE on GCP with Terraform

[English](README.md) | **简体中文**

[![terraform](https://github.com/lai3d/gcp-gke-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/lai3d/gcp-gke-terraform/actions/workflows/terraform.yml)

用 Terraform 创建一个区域级（regional）的 GKE Standard 集群：

- 自定义 VPC + 带次要地址范围的子网（VPC 原生）
- 私有节点 + Cloud NAT
- 专用的最小权限节点服务账号
- 开启 Workload Identity
- GKE Dataplane V2（托管的 Cilium/eBPF），内置 NetworkPolicy
- 自动伸缩的节点池（单独管理）

姊妹仓库：[azure-aks-terraform](https://github.com/lai3d/azure-aks-terraform) (AKS) · [aws-eks-terraform](https://github.com/lai3d/aws-eks-terraform) (EKS) · [alicloud-ack-terraform](https://github.com/lai3d/alicloud-ack-terraform) (ACK) · [tencentcloud-tke-terraform](https://github.com/lai3d/tencentcloud-tke-terraform) (TKE) · [digitalocean-doks-terraform](https://github.com/lai3d/digitalocean-doks-terraform) (DOKS) · [oci-oke-terraform](https://github.com/lai3d/oci-oke-terraform) (OKE) · [kubeadm-on-aws](https://github.com/lai3d/kubeadm-on-aws) （自建，不用 EKS）。

## 目录结构

```
bootstrap/   # 一次性：启用所需 API，创建存放 state 的 GCS bucket（本地 state）
terraform/   # GKE 集群（state 存在 GCS bucket 里）
```

## 前置条件

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [gcloud CLI](https://cloud.google.com/sdk/docs/install)
- kubectl + `gke-gcloud-auth-plugin`（`gcloud components install kubectl gke-gcloud-auth-plugin`）

```bash
gcloud auth application-default login
```

## 1. Bootstrap（每个项目一次）

启用所需的 API，并创建一个开启版本控制的私有 GCS bucket 存放 state。

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # 设置 project_id
terraform init
terraform apply
terraform output -raw backend_hcl > ../terraform/backend.hcl
```

bootstrap 自己的 state 保存在本地（`bootstrap/terraform.tfstate`，已被 gitignore）。请备份它，或者之后把它迁移进 bucket：在 `bootstrap/versions.tf` 里加上
`backend "gcs" { bucket = "<bucket>"  prefix = "bootstrap" }`，然后运行 `terraform init -migrate-state`。

这个 bucket 设置了 `prevent_destroy = true`，删除前需要先去掉它。

## 2. 集群

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # 设置 project_id
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

然后连接集群：

```bash
$(terraform output -raw get_credentials)
kubectl get nodes
```

## 网络

集群使用 **GKE Dataplane V2**（`datapath_provider = "ADVANCED_DATAPATH"`），这是 Google 托管的、基于 Cilium 的 eBPF 数据面。Kubernetes NetworkPolicy 开箱即用，不需要 Calico 或自己部署的 Cilium。

> `datapath_provider` 只能在创建时设置，修改它会重建集群。

设置 `enable_dpv2_observability = true` 可以开启 Dataplane V2 可观测性（Hubble 指标 + Hubble Relay）。之后可以通过
`kubectl -n gke-managed-dpv2-observability port-forward ...` 使用 Hubble CLI，或者在 Cloud Monitoring 里查看。

## 存储

Compute Engine Persistent Disk CSI 驱动默认开启，提供 `standard-rwo`（pd-balanced，默认）、`premium-rwo`（pd-ssd）和 `standard`（pd-standard）三个 StorageClass，都是 ReadWriteOnce。

可选插件（默认关闭），在 `terraform.tfvars` 里开关：

| 变量 | 驱动 | 用途 |
|---|---|---|
| `enable_filestore_csi` | Filestore CSI | ReadWriteMany 的 NFS 卷（最小 1 TiB；需要先启用 `file.googleapis.com`） |
| `enable_gcs_fuse_csi` | Cloud Storage FUSE CSI | 把 GCS bucket 挂载成卷（通过 Workload Identity 访问 bucket） |

## 销毁

```bash
terraform destroy
```

> 注意：集群默认是区域级的，节点分布在 3 个可用区，所以 `min_nodes = 1` 实际是 3 个节点。设置 `location = "asia-southeast1-a"` 可以改成更便宜的单可用区（zonal）集群。
