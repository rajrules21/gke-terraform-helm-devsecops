variable "project_id" {
  type        = string
  description = "GCP Project ID where the VPC and GKE subnet are provisioned."
}

variable "region" {
  type        = string
  description = "GCP region for the subnet and Cloud NAT."
}

variable "name_prefix" {
  type        = string
  description = "Prefix applied to all network resources."
}

variable "subnet_cidr" {
  type        = string
  description = "Primary CIDR range for GKE nodes."
  default     = "10.10.0.0/20"
}

variable "pods_range_name" {
  type        = string
  description = "Secondary IP range name for GKE pods."
  default     = "gke-pods"
}

variable "pods_cidr" {
  type        = string
  description = "Secondary CIDR range allocated for GKE pods."
  default     = "10.20.0.0/16"
}

variable "services_range_name" {
  type        = string
  description = "Secondary IP range name for Kubernetes services."
  default     = "gke-services"
}

variable "services_cidr" {
  type        = string
  description = "Secondary CIDR range allocated for Kubernetes services."
  default     = "10.30.0.0/20"
}
