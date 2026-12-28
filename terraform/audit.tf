resource "google_project_iam_audit_config" "storage" {
  project = var.project_id
  service = "storage.googleapis.com"
  audit_log_config {
    log_type = "ADMIN_READ"
  }
  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

resource "google_storage_bucket" "audit" {
  #checkov:skip=CKV_GCP_62:Es el destino de auditoría; registrarse a sí mismo crearía un ciclo
  name                        = "${var.project_id}-${local.name}-auditoria"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }
  retention_policy {
    retention_period = var.audit_retention_seconds
    is_locked        = var.lock_retention
  }
}

resource "google_logging_project_sink" "storage_access" {
  #checkov:skip=CKV2_GCP_4:El candado es irreversible; en pruebas queda en false (var.lock_retention)
  name                   = "${local.name}-accesos-storage"
  destination            = "storage.googleapis.com/${google_storage_bucket.audit.name}"
  unique_writer_identity = true
  # Accesos al almacenamiento (GCP) y registro de cargas por usuario (aplicación).
  filter = join(" OR ", [
    "(${join(" AND ", [
      "logName:\"cloudaudit.googleapis.com\"",
      "protoPayload.serviceName=\"storage.googleapis.com\"",
      "NOT resource.labels.bucket_name=\"${google_storage_bucket.audit.name}\"",
    ])})",
    "logName=\"projects/${var.project_id}/logs/cordillera-cargas\"",
  ])
}

resource "google_storage_bucket_iam_member" "sink" {
  bucket = google_storage_bucket.audit.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.storage_access.writer_identity
}

# El servidor solo lee la auditoría (montaje /auditoria-pipe).
resource "google_storage_bucket_iam_member" "server_audit" {
  bucket = google_storage_bucket.audit.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.server.email}"
}
