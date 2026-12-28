resource "google_storage_bucket" "receipts" {
  #checkov:skip=CKV_GCP_62:Los accesos se registran con audit logs (audit.tf), no con usage logs
  name                        = "${var.project_id}-${local.name}-comprobantes"
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age                   = var.archive_after_days
      matches_storage_class = ["STANDARD"]
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  retention_policy {
    retention_period = var.retention_seconds
    is_locked        = var.lock_retention
  }
}
