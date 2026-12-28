# Única entrada pública (N1): IP estática y certificado de Google sobre <ip>.nip.io.
resource "google_compute_global_address" "browser" {
  name  = "${local.name}-navegador"
}

resource "google_compute_managed_ssl_certificate" "browser" {
  name  = "${local.name}-navegador"
  managed {
    domains = ["${replace(google_compute_global_address.browser.address, ".", "-")}.nip.io"]
  }
}

resource "google_compute_target_https_proxy" "browser" {
  name             = "${local.name}-navegador"
  url_map          = google_compute_url_map.server.id
  ssl_certificates = [google_compute_managed_ssl_certificate.browser.id]
  ssl_policy       = google_compute_ssl_policy.modern.id
}

resource "google_compute_global_forwarding_rule" "browser" {
  name                  = "${local.name}-navegador"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.browser.id
  port_range            = "443"
  target                = google_compute_target_https_proxy.browser.id
}

output "url" {
  value = "https://${replace(google_compute_global_address.browser.address, ".", "-")}.nip.io"
}

# La entrada dejó de ser opcional: se conserva la misma dirección.
moved {
  from = google_compute_global_address.browser[0]
  to   = google_compute_global_address.browser
}

# La entrada dejó de ser opcional: se conserva la misma dirección.
moved {
  from = google_compute_managed_ssl_certificate.browser[0]
  to   = google_compute_managed_ssl_certificate.browser
}

# La entrada dejó de ser opcional: se conserva la misma dirección.
moved {
  from = google_compute_target_https_proxy.browser[0]
  to   = google_compute_target_https_proxy.browser
}

# La entrada dejó de ser opcional: se conserva la misma dirección.
moved {
  from = google_compute_global_forwarding_rule.browser[0]
  to   = google_compute_global_forwarding_rule.browser
}
