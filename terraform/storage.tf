resource "google_storage_bucket" "receipts" {
  #checkov:skip=CKV_GCP_62:El registro de accesos es el alcance de la iteración 2
  name                        = "${var.project_id}-${local.name}-comprobantes"
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  versioning {
    enabled = true
  }

  retention_policy {
    retention_period = var.retention_seconds
    is_locked        = var.lock_retention
  }
}
