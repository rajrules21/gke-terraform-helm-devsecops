output "cluster_name" {
  value       = google_container_cluster.this.name
  description = "Provisioned GKE cluster name."
}

output "cluster_endpoint" {
  value       = google_container_cluster.this.endpoint
  description = "GKE API server endpoint."
  sensitive   = true
}

output "cluster_location" {
  value       = google_container_cluster.this.location
  description = "GKE cluster location."
}
