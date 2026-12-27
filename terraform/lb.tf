data "google_secret_manager_secret_version" "tls_cert" {
  # Falso positivo: es el nombre del secreto, no su valor.
  # kics-scan ignore-line
  secret = "cp-tls-cert"
}

# Efímero: la llave privada no queda en el plan ni en el estado.
ephemeral "google_secret_manager_secret_version" "tls_key" {
  # Falso positivo: es el nombre del secreto, no su valor.
  # kics-scan ignore-line
  secret = "cp-tls-key" #checkov:skip=CKV_SECRET_6:Es el nombre del secreto, no su valor
}

resource "google_compute_ssl_certificate" "server" {
  name_prefix            = "${local.name}-"
  certificate            = data.google_secret_manager_secret_version.tls_cert.secret_data
  private_key_wo         = ephemeral.google_secret_manager_secret_version.tls_key.secret_data
  private_key_wo_version = var.tls_secret_version
  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_ssl_policy" "modern" {
  name            = local.name
  profile         = "MODERN"
  min_tls_version = "TLS_1_2"
}

resource "google_compute_global_address" "server" {
  name = local.name
}

resource "google_compute_backend_service" "server" {
  name                  = local.name
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = "HTTP"
  port_name             = "app"
  timeout_sec           = 30
  health_checks         = [google_compute_health_check.server.id]
  backend {
    group = google_compute_instance_group_manager.server.instance_group
  }
  log_config {
    enable      = true
    sample_rate = 1
  }
}

resource "google_compute_url_map" "server" {
  name            = local.name
  default_service = google_compute_backend_service.server.id
}

resource "google_compute_target_https_proxy" "server" {
  name              = local.name
  url_map           = google_compute_url_map.server.id
  ssl_certificates  = [google_compute_ssl_certificate.server.id]
  ssl_policy        = google_compute_ssl_policy.modern.id
  server_tls_policy = google_network_security_server_tls_policy.mtls.id
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "${local.name}-https"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.server.id
  port_range            = "443"
  target                = google_compute_target_https_proxy.server.id
}

output "url" {
  value = "https://${google_compute_global_address.server.address}"
}
output "receipts_bucket" {
  value = google_storage_bucket.receipts.name
}
