terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_image" "python" {
  name         = "python:3.12-slim"
  keep_locally = true
}

resource "docker_container" "webserver" {
  name  = "terraform-nginx"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 18080
    ip       = "127.0.0.1"
  }
}

resource "docker_container" "python_app" {
  name  = "terraform-python"
  image = docker_image.python.image_id

  command = ["python", "-m", "http.server", "8000", "--directory", "/tmp"]

  ports {
    internal = 8000
    external = 8081
    ip       = "127.0.0.1"
  }
}
