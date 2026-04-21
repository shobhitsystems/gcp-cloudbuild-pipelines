output "nodejs_app_url" {
  description = "Live URL of the Node.js Cloud Run service"
  value       = google_cloud_run_v2_service.nodejs.uri
}

output "python_app_url" {
  description = "Live URL of the Python Cloud Run service"
  value       = google_cloud_run_v2_service.python.uri
}

output "registry_path" {
  description = "Artifact Registry path for all pipeline images"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${var.env}-pipeline-images"
}

output "next_steps" {
  value = <<-EOT
    ✓ Cloud Build pipelines deployed.

    Node.js app: ${google_cloud_run_v2_service.nodejs.uri}
    Python app:  ${google_cloud_run_v2_service.python.uri}

    Trigger Node.js pipeline manually:
      gcloud builds submit sample-apps/nodejs/ \
        --config pipelines/nodejs/cloudbuild.yaml \
        --substitutions=_PROJECT_ID=${var.project_id},_REGION=${var.region},_ENV=${var.env},_SERVICE_NAME=${google_cloud_run_v2_service.nodejs.name},_REGISTRY=${var.region}-docker.pkg.dev,_IMAGE_NAME=nodejs-app

    Trigger Python pipeline manually:
      gcloud builds submit sample-apps/python/ \
        --config pipelines/python/cloudbuild.yaml \
        --substitutions=_PROJECT_ID=${var.project_id},_REGION=${var.region},_ENV=${var.env},_SERVICE_NAME=${google_cloud_run_v2_service.python.name},_REGISTRY=${var.region}-docker.pkg.dev,_IMAGE_NAME=python-app

    Watch builds live:
      https://console.cloud.google.com/cloud-build/builds?project=${var.project_id}
  EOT
}
