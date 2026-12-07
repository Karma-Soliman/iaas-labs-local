module "networks" {
  source          = "./modules/networks"
  project         = var.project
  frontend_subnet = var.frontend_subnet
  backend_subnet  = var.backend_subnet
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_volume" "pgdata" {
  name = "${var.project}-pgdata"

  labels {
    label = "project"
    value = var.project
  }
}
