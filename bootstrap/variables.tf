variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Bucket location (region or multi-region, e.g. ASIA)"
  type        = string
  default     = "asia-southeast1"
}

variable "bucket_name" {
  description = "State bucket name (globally unique). Defaults to <project_id>-tfstate."
  type        = string
  default     = null
}

variable "noncurrent_versions_to_keep" {
  description = "How many old versions of each state file to keep"
  type        = number
  default     = 10
}
