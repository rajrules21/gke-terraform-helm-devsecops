variable "project_id" {
  type        = string
  description = "GCP Project ID."
}

variable "region" {
  type        = string
  description = "Artifact Registry region."
}

variable "repository_id" {
  type        = string
  description = "Artifact Registry repository ID."
  default     = "sre-platform-docker"
}
