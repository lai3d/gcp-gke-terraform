output "cluster_name" {
  value = google_container_cluster.primary.name
}

output "location" {
  value = local.location
}

output "get_credentials" {
  value = "gcloud container clusters get-credentials ${google_container_cluster.primary.name} --location ${local.location} --project ${var.project_id}"
}
