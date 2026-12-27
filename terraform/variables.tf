variable "project_id" {
  type = string
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "zone" {
  type    = string
  default = "us-central1-a"
}
variable "env" {
  type = string
  validation {
    condition     = contains(["test", "prod"], var.env)
    error_message = "env debe ser test o prod."
  }
}
variable "instance_image" {
  description = "Nombre exacto de la imagen dorada (no la familia)"
  type        = string
  validation {
    condition     = can(regex("^cp-server-[0-9]{12}$", var.instance_image))
    error_message = "Usa un nombre exacto, por ejemplo cp-server-202701150930."
  }
}
variable "app_image" {
  description = "Extra opcional: imagen del portal por digest. Vacío = servicio nativo."
  type        = string
  default     = ""
  validation {
    condition     = var.app_image == "" || can(regex("@sha256:[0-9a-f]{64}$", var.app_image))
    error_message = "app_image debe referenciarse por digest (@sha256:...)."
  }
}
variable "retention_seconds" {
  type    = number
  default = 157680000 # 5 años
}
variable "lock_retention" {
  description = "Irreversible: impide reducir la retención y borrar el bucket con objetos."
  type        = bool
  default     = false
}
variable "tls_secret_version" {
  description = "Subir al rotar el certificado"
  type        = number
  default     = 1
}

variable "archive_after_days" {
  type    = number
  default = 90
}
variable "audit_retention_seconds" {
  type    = number
  default = 31536000 # 1 año
}

locals {
  name = "cp-${var.env}"
  labels = {
    proyecto         = "cordillera-comprobantes"
    ambiente         = var.env
    centro_costo     = "plataforma"
    administrado_por = "terraform"
  }
  lb_ranges  = ["130.211.0.0/22", "35.191.0.0/16"]
  iap_ranges = ["35.235.240.0/20"]
}
