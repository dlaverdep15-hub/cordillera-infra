resource "google_service_account" "server" {
  account_id   = "${local.name}-server"
  display_name = "Servidor de comprobantes (${var.env})"
}

# Crear y leer, nunca borrar ni sobrescribir.
resource "google_storage_bucket_iam_member" "server" {
  for_each = toset(["roles/storage.objectCreator", "roles/storage.objectViewer"])
  bucket   = google_storage_bucket.receipts.name
  role     = each.key
  member   = "serviceAccount:${google_service_account.server.email}"
}

resource "google_project_iam_member" "server" {
  for_each = toset(["roles/logging.logWriter", "roles/monitoring.metricWriter"])
  project  = var.project_id
  role     = each.key
  member   = "serviceAccount:${google_service_account.server.email}"
}

resource "google_artifact_registry_repository_iam_member" "server_pull" {
  repository = "cp-portal"
  location   = var.region
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.server.email}"
}

resource "google_secret_manager_secret_iam_member" "server_portal" {
  for_each  = toset(["cp-portal-users", "cp-portal-session-key"])
  secret_id = each.key
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.server.email}"
}
