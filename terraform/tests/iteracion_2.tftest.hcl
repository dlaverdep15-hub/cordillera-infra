mock_provider "google" {
  mock_ephemeral "google_secret_manager_secret_version" {
    defaults = { secret_data = "x" }
  }
}

variables {
  project_id     = "proyecto-de-prueba"
  env            = "test"
  instance_image = "cp-server-202701010000"
}

run "archivado_y_auditoria" {
  command = plan

  assert {
    condition     = one(google_storage_bucket.receipts.lifecycle_rule[*]).action != null
    error_message = "Falta la regla de ciclo de vida."
  }
  assert {
    condition     = google_storage_bucket.audit.retention_policy[0].retention_period >= 31536000
    error_message = "Los registros deben conservarse al menos 1 año."
  }
  assert {
    condition     = length(google_project_iam_audit_config.storage.audit_log_config) == 3
    error_message = "Deben registrarse lecturas, escrituras y lecturas administrativas."
  }
}
