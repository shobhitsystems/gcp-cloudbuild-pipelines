terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = { source = "hashicorp/google", version = "~> 5.0" }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable APIs
resource "google_project_service" "apis" {
  for_each = toset([
    "cloudbuild.googleapis.com",
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "secretmanager.googleapis.com",
  ])
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# Artifact Registry for all pipelines
resource "google_artifact_registry_repository" "images" {
  project       = var.project_id
  location      = var.region
  repository_id = "${var.env}-pipeline-images"
  format        = "DOCKER"
  description   = "Images built by Cloud Build pipelines demo"
  labels        = { env = var.env, managed = "terraform" }
  depends_on    = [google_project_service.apis]

  cleanup_policies {
    id     = "keep-last-10"
    action = "KEEP"
    most_recent_versions { keep_count = 10 }
  }
}

# Grant Cloud Build SA permissions
data "google_project" "project" { project_id = var.project_id }

resource "google_project_iam_member" "cloudbuild_run" {
  project = var.project_id
  role    = "roles/run.admin"
  member  = "serviceAccount:${data.google_project.project.number}@cloudbuild.gserviceaccount.com"
}

resource "google_project_iam_member" "cloudbuild_sa_user" {
  project = var.project_id
  role    = "roles/iam.serviceAccountUser"
  member  = "serviceAccount:${data.google_project.project.number}@cloudbuild.gserviceaccount.com"
}

resource "google_artifact_registry_repository_iam_member" "cloudbuild_writer" {
  project    = var.project_id
  location   = var.region
  repository = google_artifact_registry_repository.images.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${data.google_project.project.number}@cloudbuild.gserviceaccount.com"
}

# Cloud Run services — one per pipeline
resource "google_cloud_run_v2_service" "nodejs" {
  project  = var.project_id
  name     = "${var.env}-nodejs-app"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"
  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
      resources { limits = { cpu = "1", memory = "256Mi" }; cpu_idle = true }
    }
    scaling { min_instance_count = 0; max_instance_count = 3 }
  }
  traffic { type = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"; percent = 100 }
  depends_on = [google_project_service.apis]
}

resource "google_cloud_run_v2_service" "python" {
  project  = var.project_id
  name     = "${var.env}-python-app"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"
  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
      resources { limits = { cpu = "1", memory = "256Mi" }; cpu_idle = true }
    }
    scaling { min_instance_count = 0; max_instance_count = 3 }
  }
  traffic { type = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"; percent = 100 }
  depends_on = [google_project_service.apis]
}

resource "google_cloud_run_v2_service_iam_member" "nodejs_public" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.nodejs.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service_iam_member" "python_public" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.python.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Cloud Build triggers
resource "google_cloudbuild_trigger" "nodejs" {
  count       = var.github_owner != "" ? 1 : 0
  project     = var.project_id
  name        = "${var.env}-nodejs-pipeline"
  description = "Node.js: test → lint → build → scan → deploy"
  location    = "global"

  github {
    owner = var.github_owner
    name  = var.github_repo
    push  { branch = "^main$" }
  }

  substitutions = {
    _REGION       = var.region
    _PROJECT_ID   = var.project_id
    _ENV          = var.env
    _SERVICE_NAME = google_cloud_run_v2_service.nodejs.name
    _REGISTRY     = "${var.region}-docker.pkg.dev"
    _IMAGE_NAME   = "nodejs-app"
  }

  filename   = "pipelines/nodejs/cloudbuild.yaml"
  depends_on = [google_project_service.apis]
}

resource "google_cloudbuild_trigger" "python" {
  count       = var.github_owner != "" ? 1 : 0
  project     = var.project_id
  name        = "${var.env}-python-pipeline"
  description = "Python: test → lint → build → scan → deploy"
  location    = "global"

  github {
    owner = var.github_owner
    name  = var.github_repo
    push  { branch = "^main$" }
  }

  substitutions = {
    _REGION       = var.region
    _PROJECT_ID   = var.project_id
    _ENV          = var.env
    _SERVICE_NAME = google_cloud_run_v2_service.python.name
    _REGISTRY     = "${var.region}-docker.pkg.dev"
    _IMAGE_NAME   = "python-app"
  }

  filename   = "pipelines/python/cloudbuild.yaml"
  depends_on = [google_project_service.apis]
}
