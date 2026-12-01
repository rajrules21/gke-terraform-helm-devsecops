output "workload_identity_provider" {
  value       = google_iam_workload_identity_pool_provider.github.name
  description = "Full WIF provider resource name for google-github-actions/auth."
}

output "cicd_service_account_email" {
  value       = google_service_account.cicd_deployer.email
  description = "Service account impersonated by GitHub Actions."
}

output "gke_node_service_account_email" {
  value       = google_service_account.gke_nodes.email
  description = "Least-privilege service account attached to GKE worker nodes."
}

output "app_workload_service_account_email" {
  value       = google_service_account.app_workload.email
  description = "GCP service account mapped to the sre-api Kubernetes ServiceAccount."
}
