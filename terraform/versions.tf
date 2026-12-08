terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }

  # Remote state in GCS (bucket created by ../bootstrap).
  # Bucket name comes from backend.hcl: terraform init -backend-config=backend.hcl
  backend "gcs" {
    prefix = "gke"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
