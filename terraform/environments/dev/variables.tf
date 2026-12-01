variable "project_id" {
  type        = string
  description = "Target GCP Project ID."
}

variable "region" {
  type        = string
  description = "GCP Region."
  default     = "us-central1"
}

variable "zone" {
  type        = string
  description = "GCP Zone for dev zonal GKE cluster."
  default     = "us-central1-a"
}

variable "github_repository" {
  type        = string
  description = "GitHub repository in 'owner/repo' format for OIDC WIF."
}

variable "alert_email" {
  type        = string
  description = "SRE alert recipient email."
}

variable "master_authorized_networks" {
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  description = "CIDR blocks allowed to access the GKE control plane."
  default = [
    {
      cidr_block   = "10.0.0.0/8"
      display_name = "internal-vpc"
    }
  ]
}
