resource "docker_network" "frontend" {
  name     = "${var.project}-frontend"
  driver   = "bridge"
  internal = false

  ipam_config {
    subnet = var.frontend_subnet
  }

  labels {
    label = "project"
    value = var.project
  }
}

resource "docker_network" "backend" {
  name     = "${var.project}-backend"
  driver   = "bridge"
  internal = true

  ipam_config {
    subnet = var.backend_subnet
  }

  labels {
    label = "project"
    value = var.project
  }
}
