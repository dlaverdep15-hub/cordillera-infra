resource "google_compute_network" "main" {
  name                    = local.name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "app" {
  name                     = "${local.name}-app"
  region                   = var.region
  network                  = google_compute_network.main.id
  ip_cidr_range            = "10.10.0.0/24"
  private_ip_google_access = true
  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
  }
}

resource "google_compute_firewall" "lb" {
  name                    = "${local.name}-allow-lb"
  network                 = google_compute_network.main.id
  source_ranges           = local.lb_ranges
  target_service_accounts = [google_service_account.server.email]
  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }
}

resource "google_compute_firewall" "iap" {
  name                    = "${local.name}-allow-iap-ssh"
  network                 = google_compute_network.main.id
  source_ranges           = local.iap_ranges
  target_service_accounts = [google_service_account.server.email]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# Prueba de la tarea 4.2: regla insegura a propósito. No se fusiona.
resource "google_compute_firewall" "prueba_insegura" {
  name          = "cp-prueba-insegura"
  network       = google_compute_network.main.id
  source_ranges = ["0.0.0.0/0"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
