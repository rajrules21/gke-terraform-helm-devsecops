variable "project_id" {
  type        = string
  description = "GCP Project ID."
}

variable "location" {
  type        = string
  description = "GCP zone or region for the GKE cluster."
}

variable "cluster_name" {
  type        = string
  description = "Name of the GKE cluster."
}

variable "network_name" {
  type        = string
  description = "VPC network name."
}

variable "subnet_name" {
  type        = string
  description = "Subnetwork name for GKE nodes."
}

variable "pods_range_name" {
  type        = string
  description = "Secondary IP range name for pods."
}

variable "services_range_name" {
  type        = string
  description = "Secondary IP range name for services."
}

variable "node_service_account_email" {
  type        = string
  description = "Least-privilege IAM service account attached to worker nodes."
}

variable "master_ipv4_cidr_block" {
  type        = string
  description = "Private /28 CIDR for the GKE control plane."
  default     = "172.16.0.0/28"
}

variable "master_authorized_networks" {
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  description = "CIDR blocks permitted to reach the GKE control plane endpoint."
  default = [
    {
      cidr_block   = "10.0.0.0/8"
      display_name = "internal-rfc1918"
    }
  ]
}

variable "machine_type" {
  type        = string
  description = "GCE machine type for worker nodes."
  default     = "e2-medium"
}

variable "initial_node_count" {
  type        = number
  description = "Initial node count per zone."
  default     = 1
}

variable "min_node_count" {
  type        = number
  description = "Minimum nodes for cluster autoscaler."
  default     = 1
}

variable "max_node_count" {
  type        = number
  description = "Maximum nodes for cluster autoscaler."
  default     = 3
}

variable "deletion_protection" {
  type        = bool
  description = "Enable GKE cluster deletion protection."
  default     = false
}

variable "labels" {
  type        = map(string)
  description = "Resource labels applied to cluster and nodes."
  default     = {}
}
