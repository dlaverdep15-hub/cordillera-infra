resource "google_compute_ssl_policy" "modern" {
  name            = local.name
  profile         = "MODERN"
  min_tls_version = "TLS_1_2"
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

output "receipts_bucket" {
  value = google_storage_bucket.receipts.name
}
