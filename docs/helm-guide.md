# Helm Guide for This Project (`charts/sre-api`)

If you are new to Helm, this guide maps every Helm concept directly to files in [`charts/sre-api/`](../charts/sre-api/).

---

## 1. Why Use Helm Instead of Raw YAML?
With raw Kubernetes manifests (like in Project 1), deploying to `dev` vs `prod` or bumping an image tag often means editing or duplicating YAML files.

Helm solves this by splitting **structure** (templates) from **configuration** (values):
- **Templates (`templates/*.yaml`)**: Blueprints written once with `{{ .Values.* }}` placeholders.
- **Values (`values.yaml`, `values-dev.yaml`, `values-prod.yaml`)**: Environment-specific overrides.
- **Releases**: Helm tracks every deployment revision inside the cluster so `helm upgrade --atomic` rolls back automatically if health checks fail.

---

## 2. How Each File in `charts/sre-api/` Works

| File | Purpose |
| :--- | :--- |
| `Chart.yaml` | Chart metadata (`name`, `version`, `appVersion`). |
| `values.yaml` | Safe baseline defaults for all environments. |
| `values-dev.yaml` | Overrides for `dev`: 1 replica, `ClusterIP`, `DEBUG` logs, HPA/PDB disabled. |
| `values-prod.yaml` | Overrides for `prod`: `LoadBalancer`, 3–12 HPA, `PDB minAvailable: 2`, Managed Prometheus enabled. |
| `templates/_helpers.tpl` | Reusable Go-template partials (`sre-api.fullname`, `sre-api.labels`, `sre-api.selectorLabels`). |
| `templates/deployment.yaml` | Non-root container, `readOnlyRootFilesystem`, `preStop` sleep, probes, and `checksum/config` annotation so ConfigMap edits trigger a rolling update. |
| `templates/serviceaccount.yaml` | Attaches `iam.gke.io/gcp-service-account` for GKE Workload Identity. |
| `templates/networkpolicy.yaml` | Restricts pod ingress to port `8080` and egress to DNS (`:53`) + HTTPS (`:443`). |
| `templates/podmonitoring.yaml` | Instructs GKE Managed Service for Prometheus to scrape `/metrics`. |
| `templates/tests/test-connection.yaml` | Ephemeral Pod executed by `helm test` to verify `/readyz` and `/metrics` after deployment. |

---

## 3. Essential Helm Commands to Practice

```bash
# 1. Check chart syntax and template formatting
helm lint charts/sre-api -f charts/sre-api/values-prod.yaml

# 2. Preview the exact Kubernetes YAML Helm will generate (no cluster needed)
helm template sre-api charts/sre-api -f charts/sre-api/values-prod.yaml --namespace prod-app

# 3. Install or upgrade atomically (rolls back automatically if pods fail /readyz)
helm upgrade --install sre-api charts/sre-api \
  --namespace prod-app --create-namespace \
  -f charts/sre-api/values-prod.yaml \
  --set image.tag=1.0.0 \
  --atomic --wait --timeout 5m

# 4. Run the post-deploy smoke test pod
helm test sre-api --namespace prod-app

# 5. Inspect release history and roll back if needed
helm history sre-api --namespace prod-app
helm rollback sre-api 1 --namespace prod-app
```
