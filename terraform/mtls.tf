# TLS mutuo: el balanceador solo acepta clientes con certificado de la CA del ambiente.
data "google_secret_manager_secret_version" "client_ca" {
  # Falso positivo: es el nombre del secreto, no su valor.
  # kics-scan ignore-line
  secret = "cp-client-ca-cert"
}

resource "google_certificate_manager_trust_config" "clients" {
  name     = "${local.name}-clientes"
  location = "global"
  trust_stores {
    trust_anchors {
      pem_certificate = data.google_secret_manager_secret_version.client_ca.secret_data
    }
  }
}

resource "google_network_security_server_tls_policy" "mtls" {
  name     = "${local.name}-mtls"
  location = "global"
  mtls_policy {
    client_validation_mode         = "REJECT_INVALID"
    client_validation_trust_config = google_certificate_manager_trust_config.clients.id
  }
}
