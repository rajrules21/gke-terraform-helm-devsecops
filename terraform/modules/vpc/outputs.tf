output "network_name" {
  value       = google_compute_network.this.name
  description = "VPC network name."
}

output "network_id" {
  value       = google_compute_network.this.id
  description = "VPC network resource ID."
}

output "subnet_name" {
  value       = google_compute_subnetwork.gke.name
  description = "GKE subnetwork name."
}

output "pods_range_name" {
  value       = var.pods_range_name
  description = "Secondary range name for pods."
}

output "services_range_name" {
  value       = var.services_range_name
  description = "Secondary range name for services."
}
