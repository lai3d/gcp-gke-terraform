variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-southeast1"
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
