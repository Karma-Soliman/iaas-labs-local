output "containers" {
  value = [
    docker_container.proxy.name,
    docker_container.app.name,
    docker_container.db.name
  ]
}

output "url" {
  value = "http://${var.host_ip}:${var.proxy_port}/"
}

output "db_password" {
  value     = random_password.db.result
  sensitive = true
}
