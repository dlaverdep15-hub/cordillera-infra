resource "google_compute_instance_template" "server" {
  name_prefix  = "${local.name}-"
  machine_type = "e2-custom-2-4096"
  region       = var.region

  disk {
    source_image = "projects/${var.project_id}/global/images/${var.instance_image}"
    disk_type    = "pd-balanced"
    disk_size_gb = 20
    boot         = true
    auto_delete  = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app.id
    # Sin access_config: la VM no tiene IP pública.
  }

  service_account {
    email  = google_service_account.server.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  metadata = {
    enable-oslogin         = "TRUE"
    block-project-ssh-keys = "TRUE"
    receipts-bucket        = google_storage_bucket.receipts.name
    app-image              = var.app_image
    audit-bucket           = "${var.project_id}-${local.name}-auditoria"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_health_check" "server" {
  name                = local.name
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3
  http_health_check {
    port         = 8080
    request_path = "/health"
  }
}

resource "google_compute_instance_group_manager" "server" {
  name               = local.name
  zone               = var.zone
  base_instance_name = local.name
  target_size        = 2

  version {
    instance_template = google_compute_instance_template.server.id
  }

  named_port {
    name = "app"
    port = 8080
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.server.id
    initial_delay_sec = 120
  }

  update_policy {
    type                  = "PROACTIVE"
    minimal_action        = "REPLACE"
    max_surge_fixed       = 1
    max_unavailable_fixed = 0
  }
}
