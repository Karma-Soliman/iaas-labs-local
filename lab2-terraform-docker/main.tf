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

resource "docker_image" "postgres" {
  name         = var.postgres_image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = true
}

resource "docker_image" "app" {
  name = "${var.project}-app:1.0.0"

  build {
    context = abspath("${path.module}/../lab-ch4-docker/app")
    label = {
      project = var.project
    }
  }
}

resource "docker_container" "db" {
  name    = "${var.project}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=notes",
    "POSTGRES_USER=notes",
    "POSTGRES_PASSWORD=${random_password.db.result}"
  ]

  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test         = ["CMD-SHELL", "pg_isready -U notes -d notes"]
    interval     = "5s"
    timeout      = "3s"
    retries      = 10
    start_period = "10s"
  }

  labels {
    label = "project"
    value = var.project
  }
}

resource "docker_container" "app" {
  name    = "${var.project}-app"
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  env = [
    "DB_HOST=db",
    "DB_NAME=notes",
    "DB_USER=notes",
    "DB_PASSWORD=${random_password.db.result}",
    "PORT=5000"
  ]

  networks_advanced {
    name    = module.networks.frontend_name
    aliases = ["app"]
  }

  networks_advanced {
    name = module.networks.backend_name
  }

  labels {
    label = "project"
    value = var.project
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "${var.project}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = module.networks.frontend_name
  }

  ports {
    internal = 80
    external = var.proxy_port
    ip       = var.proxy_bind_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"

    content = templatefile("${path.module}/proxy/default.conf.tftpl", {
      app_name = "app"
      app_port = 5000
    })
  }

  labels {
    label = "project"
    value = var.project
  }

  depends_on = [docker_container.app]
}
