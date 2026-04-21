# gcp-cloudbuild-pipelines

> **Demo repo by [Shobhit Systems](https://shobhitsystems.com)** — production CI/CD pipelines using Google Cloud Build natively, no GitHub Actions required.

For companies that want to stay fully inside GCP for their CI/CD. No GitHub Actions, no external dependencies — everything runs in Cloud Build.

**What this deploys:**
- Artifact Registry for Docker images (with cleanup policies)
- Cloud Build trigger for a **Node.js** app — test → lint → build → Trivy scan → deploy → smoke test
- Cloud Build trigger for a **Python** app — pytest → flake8 → build → Trivy scan → deploy → smoke test
- Two Cloud Run services — one per language, publicly accessible

**Time to deploy: ~6 minutes**

---

## Prerequisites

```bash
gcloud services enable \
  cloudbuild.googleapis.com \
  run.googleapis.com \
  artifactregistry.googleapis.com \
  --project=YOUR_PROJECT_ID
```

Connect your GitHub repo to Cloud Build (one-time, in Console):
```
Cloud Build → Triggers → Connect Repository → GitHub → Authorize → Select repo
```

---

## Deploy

```bash
git clone https://github.com/shobhit-systems/gcp-cloudbuild-pipelines
cd gcp-cloudbuild-pipelines
cp terraform.tfvars.example terraform.tfvars
vim terraform.tfvars   # fill in project_id; github_owner + github_repo optional

terraform init && terraform apply
terraform output       # shows app URLs and manual trigger commands
```

---

## Run pipelines manually (no GitHub needed)

```bash
# Node.js pipeline
gcloud builds submit sample-apps/nodejs/ \
  --config pipelines/nodejs/cloudbuild.yaml \
  --substitutions=_PROJECT_ID=YOUR_PROJECT,_REGION=asia-south1,_ENV=demo,\
_SERVICE_NAME=demo-nodejs-app,_REGISTRY=asia-south1-docker.pkg.dev,_IMAGE_NAME=nodejs-app

# Python pipeline
gcloud builds submit sample-apps/python/ \
  --config pipelines/python/cloudbuild.yaml \
  --substitutions=_PROJECT_ID=YOUR_PROJECT,_REGION=asia-south1,_ENV=demo,\
_SERVICE_NAME=demo-python-app,_REGISTRY=asia-south1-docker.pkg.dev,_IMAGE_NAME=python-app
```

Watch builds live:
```
https://console.cloud.google.com/cloud-build/builds?project=YOUR_PROJECT_ID
```

---

## Pipeline steps

Both pipelines follow the same structure:

| Step | Node.js | Python |
|---|---|---|
| 1 | `npm ci` | `pip install -r requirements.txt` |
| 2 | `npm test` | `pytest tests/ -v` |
| 3 | `npm run lint` | `flake8 app.py` |
| 4 | `docker build` (SHA-tagged) | `docker build` (SHA-tagged) |
| 5 | `trivy image` (blocks on CRITICAL) | `trivy image` (blocks on CRITICAL) |
| 6 | `docker push` to Artifact Registry | `docker push` to Artifact Registry |
| 7 | `gcloud run deploy` | `gcloud run deploy` |
| 8 | smoke test + auto-rollback | smoke test + auto-rollback |

---

## Variable reference

| Variable | Required | Default | Description |
|---|---|---|---|
| `project_id` | yes | — | GCP project ID |
| `region` | no | `asia-south1` | GCP region |
| `env` | no | `demo` | Resource label prefix |
| `github_owner` | no | `""` | GitHub user/org (triggers only created if set) |
| `github_repo` | no | `""` | GitHub repo name |

---

## Teardown

```bash
terraform destroy
```

---

> Built by [Shobhit Systems](https://shobhitsystems.com) · hello@shobhitsystems.com
