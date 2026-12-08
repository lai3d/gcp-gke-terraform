variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-southeast1"
}

variable "location" {
  description = "Cluster location: a region (regional cluster, nodes in 3 zones) or a zone (zonal, cheaper for testing). Defaults to var.region."
  type        = string
  default     = null
}

variable "cluster_name" {
  description = "GKE cluster name"
  type        = string
  default     = "my-gke"
}

variable "machine_type" {
  description = "Node machine type"
  type        = string
  default     = "e2-standard-2"
}

variable "min_nodes" {
  description = "Min nodes per zone"
  type        = number
  default     = 1
}

variable "max_nodes" {
  description = "Max nodes per zone"
  type        = number
  default     = 3
}

variable "enable_filestore_csi" {
  description = "Enable the Filestore CSI driver (ReadWriteMany NFS volumes). Requires file.googleapis.com."
  type        = bool
  default     = false
}

variable "enable_gcs_fuse_csi" {
  description = "Enable the Cloud Storage FUSE CSI driver (mount GCS buckets as volumes)."
  type        = bool
  default     = false
}

variable "enable_dpv2_observability" {
  description = "Enable GKE Dataplane V2 observability (Cilium/Hubble metrics + Hubble Relay)."
  type        = bool
  default     = false
}
