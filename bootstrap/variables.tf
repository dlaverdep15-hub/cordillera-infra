variable "project_id" {
  type = string
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "env" {
  type    = string
  default = "test"
}
variable "infra_sub_prefix" {
  default     = ""
  description = "Prefijo del claim sub del repo de infraestructura"
  type        = string
}
variable "portal_sub_prefix" {
  default     = ""
  description = "Prefijo del claim sub del repo de la aplicación"
  type        = string
}
variable "labels" {
  type = map(string)
  default = {
    proyecto         = "cordillera-comprobantes"
    ambiente         = "compartido"
    centro_costo     = "plataforma"
    administrado_por = "terraform"
  }
}

output "state_bucket" {
  value = google_storage_bucket.state.name
}
output "wif_provider" {
  value = one(google_iam_workload_identity_pool_provider.github[*].name)
}
output "service_accounts" {
  value = { for k, v in google_service_account.ci : k => v.email }
}
variable "create_ci_identities" {
  description = "false cuando el pipeline usa una federación y cuenta de servicio ya existentes"
  type        = bool
  default     = true
}
