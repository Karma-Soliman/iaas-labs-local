variable "docker_host" {
  description = "Docker daemon connection address"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "project" {
  description = "Project name"
  type        = string
  default     = "notes"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,15}$", var.project))
    error_message = "Use 3 to 16 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "frontend_subnet" {
  description = "Frontend Docker network subnet"
  type        = string
  default     = "172.30.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.frontend_subnet))
    error_message = "Frontend subnet must be a valid IPv4 CIDR."
  }
}

variable "backend_subnet" {
  description = "Backend Docker network subnet"
  type        = string
  default     = "172.30.2.0/24"

  validation {
    condition     = can(cidrnetmask(var.backend_subnet))
    error_message = "Backend subnet must be a valid IPv4 CIDR."
  }
}

variable "proxy_port" {
  description = "Published HTTP port"
  type        = number
  default     = 8080

  validation {
    condition = (
      var.proxy_port >= 1024 &&
      var.proxy_port <= 65535 &&
      floor(var.proxy_port) == var.proxy_port
    )
    error_message = "Proxy port must be an integer between 1024 and 65535."
  }
}

variable "proxy_bind_ip" {
  description = "Proxy bind IP address"
  type        = string
  default     = "0.0.0.0"
}

variable "postgres_image" {
  description = "PostgreSQL Docker image"
  type        = string
  default     = "postgres:16-alpine"
}

variable "nginx_image" {
  description = "Nginx Docker image"
  type        = string
  default     = "nginx:1.27-alpine"
}

variable "host_ip" {
  description = "Docker host administration IP"
  type        = string
  default     = "192.168.56.20"
}
