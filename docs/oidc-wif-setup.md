# Keyless CI/CD Setup: GitHub Actions + GCP Workload Identity Federation

Instead of exporting a long-lived JSON Service Account key into GitHub Secrets, this project uses **OIDC Workload Identity Federation (WIF)**.

## How It Works
1. GitHub Actions requests a short-lived signed OIDC JWT (`id-token: write`) scoped to `rajrules21/gke-terraform-helm-devsecops`.
2. `google-github-actions/auth@v2` exchanges that JWT with GCP STS via the Workload Identity Pool created in [`terraform/modules/iam_wif/main.tf`](../terraform/modules/iam_wif/main.tf).
3. GCP validates `assertion.repository == var.github_repository` and issues a short-lived access token impersonating `sre-<env>-cicd-sa`.

## GitHub Repository Configuration
After bootstrapping Terraform once for an environment, configure these GitHub Secrets & Variables (per environment `dev` / `prod` or at repo level):

- **Secrets:**
  - `GCP_WIF_PROVIDER`: Value of Terraform output `workload_identity_provider`
  - `GCP_CICD_SA_EMAIL`: Value of Terraform output `cicd_service_account_email`
- **Variables:**
  - `GCP_PROJECT_ID`: Your GCP Project ID
  - `GCP_REGION`: e.g., `us-central1`
  - `SRE_ALERT_EMAIL`: Email address for Cloud Monitoring alerts

For `prod`, enable **Required reviewers** on the `prod` GitHub Environment so `terraform apply` and Helm production rollouts pause for manual approval.
