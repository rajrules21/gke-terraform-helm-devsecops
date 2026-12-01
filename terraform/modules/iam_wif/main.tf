# Keyless GitHub Actions authentication via Workload Identity Federation (OIDC)
resource "google_iam_workload_identity_pool" "github" {
  project                   = var.project_id
  workload_identity_pool_id = "${var.name_prefix}-github-pool"
  display_name              = "GitHub Actions OIDC Pool"
  description               = "Keyless OIDC identity pool scoped to GitHub Actions CI/CD"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-oidc"
  display_name                       = "GitHub OIDC Provider"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.actor"      = "assertion.actor"
    "attribute.repository" = "assertion.repository"
    "attribute.ref"        = "assertion.ref"
  }

  # Restrict federation strictly to the target GitHub repository
  attribute_condition = "assertion.repository == '${var.github_repository}'"
}

# Least-privilege CI/CD deployer service account
resource "google_service_account" "cicd_deployer" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-cicd-sa"
  display_name = "CI/CD Deployer Service Account"
}

resource "google_service_account_iam_member" "wif_impersonation" {
  service_account_id = google_service_account.cicd_deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_repository}"
}

resource "google_project_iam_member" "cicd_roles" {
  for_each = toset([
    "roles/artifactregistry.writer",
    "roles/container.developer",
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.cicd_deployer.email}"
}

# Dedicated GKE node service account (least privilege)
resource "google_service_account" "gke_nodes" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-gke-node-sa"
  display_name = "GKE Node Pool Service Account"
}

resource "google_project_iam_member" "gke_node_roles" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/artifactregistry.reader",
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

# GKE Pod Workload Identity binding (Kubernetes ServiceAccount -> GCP IAM SA)
resource "google_service_account" "app_workload" {
  project      = var.project_id
  account_id   = "${var.name_prefix}-app-sa"
  display_name = "sre-api GKE Workload Identity Service Account"
}

resource "google_service_account_iam_member" "pod_workload_identity" {
  service_account_id = google_service_account.app_workload.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.k8s_namespace}/${var.k8s_service_account_name}]"
}
