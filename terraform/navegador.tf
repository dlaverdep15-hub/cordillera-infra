# Entrada para personas: nombre público y certificado de Google, sin certificado de cliente.
# Solo existe con el portal desplegado, que exige inicio de sesión.
resource "google_compute_global_address" "browser" {
  count = var.app_image == "" ? 0 : 1
  name  = "${local.name}-navegador"
}

resource "google_compute_managed_ssl_certificate" "browser" {
  count = var.app_image == "" ? 0 : 1
  name  = "${local.name}-navegador"
  managed {
    domains = ["${replace(google_compute_global_address.browser[0].address, ".", "-")}.nip.io"]
  }
}

resource "google_compute_target_https_proxy" "browser" {
  count            = var.app_image == "" ? 0 : 1
  name             = "${local.name}-navegador"
  url_map          = google_compute_url_map.server.id
  ssl_certificates = [google_compute_managed_ssl_certificate.browser[0].id]
  ssl_policy       = google_compute_ssl_policy.modern.id
}

resource "google_compute_global_forwarding_rule" "browser" {
  count                 = var.app_image == "" ? 0 : 1
  name                  = "${local.name}-navegador"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.browser[0].id
  port_range            = "443"
  target                = google_compute_target_https_proxy.browser[0].id
}

output "browser_url" {
  value = var.app_image == "" ? "" : "https://${replace(google_compute_global_address.browser[0].address, ".", "-")}.nip.io"
}
