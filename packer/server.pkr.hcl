packer {
  required_plugins {
    googlecompute = {
      source  = "github.com/hashicorp/googlecompute"
      version = "~> 1.2"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1.1"
    }
  }
}

variable "project_id" { type = string }
variable "zone" {
  type    = string
  default = "us-central1-a"
}

locals {
  stamp = formatdate("YYYYMMDDhhmm", timestamp())
}

source "googlecompute" "server" {
  project_id          = var.project_id
  zone                = var.zone
  source_image_family = "ubuntu-2404-lts-amd64"
  image_name          = "cp-server-${local.stamp}"
  image_family        = "cp-server"
  image_labels = {
    proyecto         = "cordillera-comprobantes"
    ambiente         = "compartido"
    centro_costo     = "plataforma"
    administrado_por = "packer"
  }
  machine_type = "e2-medium"
  ssh_username = "packer"
  # La VM de construcción es temporal y sí necesita salida para instalar paquetes.
  use_iap      = true
  subnetwork   = "cp-build"

  disable_default_service_account = true
}

build {
  sources = ["source.googlecompute.server"]
  provisioner "ansible" {
    playbook_file = "../ansible/playbook.yml"
    use_proxy     = false
  }
}
