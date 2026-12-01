variable "project_id" {
  type        = string
  description = "GCP Project ID."
}

variable "name_prefix" {
  type        = string
  description = "Environment prefix for alert titles."
}

variable "cluster_name" {
  type        = string
  description = "GKE cluster name monitored by alert policies."
}

variable "alert_email" {
  type        = string
  description = "Email address for SRE alert notifications."
}
