variable "project_id" {
  type        = string
  description = "GCP Project ID."
}

variable "name_prefix" {
  type        = string
  description = "Short prefix for IAM service accounts and WIF pools."
}

variable "github_repository" {
  type        = string
  description = "GitHub repository in 'owner/repo' format allowed to assume the CI/CD SA."
}

variable "k8s_namespace" {
  type        = string
  description = "Kubernetes namespace running the workload."
  default     = "prod-app"
}

variable "k8s_service_account_name" {
  type        = string
  description = "Kubernetes ServiceAccount name bound via GKE Workload Identity."
  default     = "sre-api"
}
