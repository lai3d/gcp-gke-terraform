output "bucket_name" {
  value = google_storage_bucket.tfstate.name
}

output "backend_hcl" {
  description = "Contents for terraform/backend.hcl"
  value       = "bucket = \"${google_storage_bucket.tfstate.name}\"\n"
}
