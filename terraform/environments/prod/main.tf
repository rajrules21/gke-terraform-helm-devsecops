locals {
  name_prefix = "sre-prod"
  labels = {
    env        = "prod"
    managed-by = "terraform"
    workload   = "sre-api"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  project_id    = var.project_id
  region        = var.region
  name_prefix   = local.name_prefix
  subnet_cidr   = "10.110.0.0/20"
  pods_cidr     = "10.120.0.0/16"
  services_cidr = "10.130.0.0/20"
}

module "iam_wif" {
  source = "../../modules/iam_wif"

  project_id        = var.project_id
  name_prefix       = local.name_prefix
  github_repository = var.github_repository
  k8s_namespace     = "prod-app"
}

module "artifact_registry" {
  source = "../../modules/artifact_registry"

  project_id    = var.project_id
  region        = var.region
  repository_id = "${local.name_prefix}-docker"
}

module "gke" {
  source = "../../modules/gke"

  project_id                 = var.project_id
  location                   = var.region # Regional multi-zone control plane & nodes for HA
  cluster_name               = "${local.name_prefix}-gke"
  network_name               = module.vpc.network_name
  subnet_name                = module.vpc.subnet_name
  pods_range_name            = module.vpc.pods_range_name
  services_range_name        = module.vpc.services_range_name
  node_service_account_email = module.iam_wif.gke_node_service_account_email
  master_authorized_networks = var.master_authorized_networks
  machine_type               = "e2-standard-2"
  initial_node_count         = 1 # 1 per zone = 3 nodes across regional zones
  min_node_count             = 1
  max_node_count             = 4
  deletion_protection        = true
  labels                     = local.labels
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_id   = var.project_id
  name_prefix  = local.name_prefix
  cluster_name = module.gke.cluster_name
  alert_email  = var.alert_email
}
