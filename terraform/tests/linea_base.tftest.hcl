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

run "retencion_y_acceso" {
  command = plan

  assert {
    condition     = google_storage_bucket.receipts.retention_policy[0].retention_period >= 157680000
    error_message = "La retención debe ser de al menos 5 años (N3)."
  }
  assert {
    condition     = google_storage_bucket.receipts.public_access_prevention == "enforced"
    error_message = "El bucket no puede ser público."
  }
  assert {
    condition     = !contains([for m in google_storage_bucket_iam_member.server : m.role], "roles/storage.objectAdmin")
    error_message = "El servidor no puede borrar comprobantes (N4)."
  }
}

run "servidor" {
  command = plan

  assert {
    condition     = length(google_compute_instance_template.server.network_interface[0].access_config) == 0
    error_message = "La VM no puede tener IP pública (N2)."
  }
  assert {
    condition     = google_compute_instance_group_manager.server.update_policy[0].max_unavailable_fixed == 0
    error_message = "El reemplazo no puede retirar la VM antes de tener otra (N5)."
  }
}

run "imagen_por_familia_rechazada" {
  command = plan
  variables {
    instance_image = "cp-server"
  }
  expect_failures = [var.instance_image]
}

run "tls_mutuo" {
  command = plan

  assert {
    condition     = google_network_security_server_tls_policy.mtls.mtls_policy[0].client_validation_mode == "REJECT_INVALID"
    error_message = "El balanceador debe rechazar clientes sin certificado válido (N2)."
  }
}

run "navegador_solo_con_portal" {
  command = plan

  assert {
    condition     = length(google_compute_global_forwarding_rule.browser) == 0
    error_message = "Sin portal no hay entrada sin certificado de cliente."
  }
}
