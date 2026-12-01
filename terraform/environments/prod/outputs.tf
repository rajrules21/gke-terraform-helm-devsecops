output "cluster_name" {
  value       = module.gke.cluster_name
  description = "Provisioned regional GKE cluster name."
}

output "artifact_registry_url" {
  value       = module.artifact_registry.repository_url
  description = "Artifact Registry repository URL."
}

output "workload_identity_provider" {
  value       = module.iam_wif.workload_identity_provider
  description = "WIF provider path for GitHub Actions."
}

output "cicd_service_account_email" {
  value       = module.iam_wif.cicd_service_account_email
  description = "CI/CD service account email."
}

output "app_workload_service_account_email" {
  value       = module.iam_wif.app_workload_service_account_email
  description = "GCP SA bound to the Kubernetes ServiceAccount."
}
