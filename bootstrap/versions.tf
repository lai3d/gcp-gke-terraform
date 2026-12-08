terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }

  # Bootstrap uses local state on purpose (chicken-and-egg: it creates the
  # remote state bucket). Keep terraform.tfstate safe, or migrate it into the
  # bucket afterwards — see README.
}

provider "google" {
  project = var.project_id
  region  = var.region
}
