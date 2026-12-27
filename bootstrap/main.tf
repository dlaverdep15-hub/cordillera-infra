# Se ejecuta una sola vez, a mano, con estado local. Crea lo que el pipeline necesita para existir.
terraform {
  required_version = ">= 1.11, < 2.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

provider "google" {
  project        = var.project_id
  region         = var.region
  default_labels = var.labels
}

resource "google_project_service" "apis" {
  for_each = toset([
    "artifactregistry.googleapis.com",
    "certificatemanager.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "compute.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "iap.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "networksecurity.googleapis.com",
    "secretmanager.googleapis.com",
    "storage.googleapis.com",
    "sts.googleapis.com",
  ])
  service            = each.key
  disable_on_destroy = false
}

resource "google_storage_bucket" "state" {
  #checkov:skip=CKV_GCP_62:El acceso al estado se audita en la iteración 2
  name                        = "${var.project_id}-tfstate"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  versioning {
    enabled = true
  }
  depends_on = [google_project_service.apis]
}

resource "google_artifact_registry_repository" "portal" {
  #checkov:skip=CKV_GCP_84:Cifrado administrado por Google; CMEK queda fuera de alcance
  repository_id = "cp-portal"
  location      = var.region
  format        = "DOCKER"
  docker_config {
    immutable_tags = true
  }
  depends_on = [google_project_service.apis]
}

resource "google_secret_manager_secret" "tls" {
  for_each  = toset(["cp-tls-cert", "cp-tls-key", "cp-portal-users", "cp-portal-session-key", "cp-client-ca-cert", "cp-client-cert", "cp-client-key", "cp-portal-demo-password"])
  secret_id = each.key
  replication {
    auto {}
  }
  depends_on = [google_project_service.apis]
}

# Red aislada para la VM temporal de Packer (necesita salida; la del servidor no).
resource "google_compute_network" "build" {
  name                    = "cp-build"
  auto_create_subnetworks = false
  depends_on              = [google_project_service.apis]
}

resource "google_compute_subnetwork" "build" {
  name                     = "cp-build"
  region                   = var.region
  network                  = google_compute_network.build.id
  ip_cidr_range            = "10.20.0.0/28"
  private_ip_google_access = true
  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
  }
}

resource "google_compute_firewall" "build_iap" {
  name          = "cp-build-allow-iap-ssh"
  network       = google_compute_network.build.id
  source_ranges = ["35.235.240.0/20"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
