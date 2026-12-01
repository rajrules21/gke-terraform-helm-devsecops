# Production GKE Platform: Modular Terraform, Helm & DevSecOps CI/CD

An end-to-end **Site Reliability & DevSecOps Platform Engineering** project on **Google Cloud Platform (GCP)** that provisions a private, Workload-Identity-enabled **GKE** cluster using **Modular Terraform**, packages a hardened **Python FastAPI** microservice with **Helm**, and delivers releases through **keyless GitHub Actions (OIDC)** with **Trivy** security gates, **SBOM** generation, **Calico NetworkPolicies**, and **Managed Prometheus** alerting.

---

## Architecture Overview

### Topology View
![GKE Terraform Helm DevSecOps Topology](./docs/architecture-drawio-style.png)

### Detailed Component View
![GKE Terraform Helm DevSecOps Architecture](./docs/architecture.png)

---

## Repository Structure

```text
gke-terraform-helm-devsecops/
├── .gitattributes                         # Enforce LF line endings across Terraform, Helm, Python & YAML
├── .gitignore                             # Ignore .venv, .terraform/, *.tfstate, tfvars, and scan artifacts
├── README.md                              # Architecture overview, repository structure, and platform guide
├── .github/
│   └── workflows/
│       ├── pr-ci-devsecops.yml            # PR gate: terraform fmt/validate/tflint, pytest, Trivy, SBOM, helm lint
│       ├── infra-terraform.yml            # OIDC-authenticated Terraform plan/apply/destroy (dev & prod gates)
│       └── cd-helm-deploy.yml             # Build -> Trivy gate -> Artifact Registry -> atomic Helm deploy + test
├── app/
│   ├── Dockerfile                         # Multi-stage, non-root (UID 10001) hardened Python 3.12 container
│   ├── .dockerignore                      # Exclude caches, tests, and local venv from image build context
│   ├── pyproject.toml                     # sre-api package metadata and pytest configuration
│   ├── requirements.txt                   # FastAPI, Uvicorn, and prometheus-client runtime dependencies
│   ├── requirements-dev.txt               # pytest and httpx test dependencies
│   ├── src/sre_api/
│   │   ├── __init__.py                    # Package version metadata
│   │   └── main.py                        # FastAPI service exposing /, /healthz, /readyz, and /metrics
│   └── tests/
│       └── test_app.py                    # Unit tests for metadata, readiness, liveness, and Prometheus metrics
├── charts/
│   └── sre-api/                           # Reusable Helm chart parameterized for dev and prod
│       ├── .helmignore
│       ├── Chart.yaml                     # Chart metadata (v0.1.0, appVersion 1.0.0)
│       ├── values.yaml                    # Baseline defaults (probes, resources, NetworkPolicy, security)
│       ├── values-dev.yaml                # Dev overrides (1 replica, ClusterIP, DEBUG logging)
│       ├── values-prod.yaml               # Prod overrides (LoadBalancer, HPA 3..12, PDB=2, PodMonitoring)
│       └── templates/
│           ├── _helpers.tpl               # Reusable template partials (names, labels, selectorLabels)
│           ├── configmap.yaml             # Runtime environment config (checksum triggers clean rollouts)
│           ├── deployment.yaml            # Hardened Pod spec (readOnlyRootFS, preStop, podAntiAffinity)
│           ├── hpa.yaml                   # HorizontalPodAutoscaler (autoscaling/v2)
│           ├── networkpolicy.yaml         # Calico zero-trust ingress (:8080) and DNS/HTTPS egress
│           ├── pdb.yaml                   # PodDisruptionBudget (policy/v1)
│           ├── podmonitoring.yaml         # GKE Managed Service for Prometheus scrape config (/metrics)
│           ├── service.yaml               # ClusterIP (dev) / LoadBalancer (prod) Service
│           ├── serviceaccount.yaml        # GKE Workload Identity annotation (iam.gke.io/gcp-service-account)
│           └── tests/
│               └── test-connection.yaml   # Post-deploy `helm test` smoke check (/readyz & /metrics)
├── docs/
│   ├── architecture.png                   # Detailed platform & DevSecOps component diagram
│   ├── architecture.svg                   # Editable vector source for the detailed diagram
│   ├── architecture-drawio-style.png      # Topology / icon-flow architecture diagram
│   ├── architecture-drawio-style.svg      # Editable vector source for the topology diagram
│   ├── helm-guide.md                      # Hands-on Helm guide mapped directly to charts/sre-api/
│   └── oidc-wif-setup.md                  # Keyless GitHub Actions -> GCP Workload Identity Federation guide
└── terraform/
    ├── .tflint.hcl                        # TFLint ruleset configuration
    ├── environments/
    │   ├── dev/                           # Zonal dev cluster environment + backend.tf.example + tfvars.example
    │   └── prod/                          # Regional multi-zone HA prod cluster + deletion protection
    └── modules/
        ├── artifact_registry/             # Private Docker registry + automated image cleanup policies
        ├── gke/                           # Private GKE cluster, Shielded Nodes, Calico, WI & Managed Prometheus
        ├── iam_wif/                       # GitHub OIDC WIF pool/provider + least-privilege node/pod SAs
        ├── monitoring/                    # Cloud Monitoring email channel + container restart & CPU alerts
        └── vpc/                           # Custom VPC, secondary Pod/Service CIDRs, Flow Logs & Cloud NAT
```

---

## Core Engineering & DevSecOps Capabilities

### 1. Modular Terraform Infrastructure (`terraform/`)
- **Private GKE Networking (`modules/vpc`):** Custom VPC with IP-alias secondary ranges (`gke-pods`, `gke-services`), VPC Flow Logs, Cloud Router, and Cloud NAT for private node egress.
- **Keyless CI/CD & Pod Identity (`modules/iam_wif`):** Provisions GitHub Actions **Workload Identity Federation (OIDC)** scoped to `assertion.repository`, eliminating static JSON keys, plus GKE Workload Identity binding for `sre-api` pods.
- **Hardened Private Cluster (`modules/gke`):** Enables private nodes, Shielded Nodes (Secure Boot + integrity monitoring), `master_authorized_networks`, Calico NetworkPolicy enforcement, and Managed Service for Prometheus.
- **Cost-Safe Artifact Registry & Alerting (`modules/artifact_registry`, `modules/monitoring`):** Automated image cleanup policies plus Cloud Monitoring alert policies for container restart spikes and node CPU saturation.

### 2. Observable Python Microservice & Helm Chart (`app/` + `charts/sre-api/`)
- **FastAPI Service (`app/src/sre_api/main.py`):** Emits single-line JSON logs and exposes `/`, `/healthz`, `/readyz`, and `/metrics` (`http_requests_total`, `http_request_duration_seconds`).
- **Hardened Runtime:** Multi-stage Docker build running as non-root `UID 10001` with `readOnlyRootFilesystem: true`, dropped Linux capabilities, `RuntimeDefault` seccomp, and `automountServiceAccountToken: false`.
- **Helm Multi-Environment Delivery:** Single chart rendered via `values-dev.yaml` or `values-prod.yaml`, with `checksum/config` rollout annotations, `preStop` draining, `NetworkPolicy`, `PodDisruptionBudget`, `HPA`, `PodMonitoring`, and `helm test` verification. See [`docs/helm-guide.md`](./docs/helm-guide.md).

### 3. Shift-Left DevSecOps Pipelines (`.github/workflows/`)
- **PR Gate (`pr-ci-devsecops.yml`):** Runs `terraform fmt`, `terraform validate`, `tflint`, **Trivy IaC scan**, Python `pytest`, Docker build, **Trivy CVE scan**, **CycloneDX SBOM** artifact generation, `helm lint`, and **Trivy Kubernetes config scan**.
- **Infrastructure Delivery (`infra-terraform.yml`):** OIDC-authenticated `plan` / `apply` / `destroy` per environment (`dev` / `prod` approval gates).
- **Atomic Application CD (`cd-helm-deploy.yml`):** Builds, scans with Trivy before push, pushes `:GITHUB_SHA` to Artifact Registry, runs `helm upgrade --install --atomic --wait`, and executes `helm test`.

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Cloud & Kubernetes** | GCP (GKE Private Cluster, VPC, Cloud NAT, Artifact Registry, Cloud Monitoring, IAM WIF) |
| **IaC & Packaging** | Terraform (`>= 1.6`, `hashicorp/google ~> 6.0`), TFLint, Helm v3 |
| **Application & Tests** | Python 3.12, FastAPI, Uvicorn, `prometheus-client`, `pytest` |
| **DevSecOps & CI/CD** | GitHub Actions (OIDC), Trivy (IaC, Container, K8s), CycloneDX SBOM, Calico `NetworkPolicy` |

---

## Local Validation

```bash
# 1. Python microservice unit tests
cd app
python -m venv .venv
# Linux/macOS: source .venv/bin/activate | Windows: .\.venv\Scripts\Activate.ps1
pip install -e ".[dev]"
pytest

# 2. Terraform formatting, validation & linting (no GCP credentials required)
cd ../terraform
terraform fmt -check -recursive .
for env in dev prod; do
  (cd "environments/${env}" && terraform init -backend=false && terraform validate && tflint --init --config=../../.tflint.hcl && tflint --config=../../.tflint.hcl)
done

# 3. Helm lint & manifest rendering (requires helm v3)
cd ..
helm lint charts/sre-api -f charts/sre-api/values-dev.yaml
helm lint charts/sre-api -f charts/sre-api/values-prod.yaml
helm template sre-api charts/sre-api -f charts/sre-api/values-prod.yaml
```

For setting up GitHub Actions OIDC authentication against your GCP project, follow [`docs/oidc-wif-setup.md`](./docs/oidc-wif-setup.md).
