terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# Network shared by both containers
resource "docker_network" "pa3" {
  name = "pa3-net"
}

# Volume the app writes to and the report reads from
resource "docker_volume" "out" {
  name = "pa3-out"
}

# Base image for the report container
resource "docker_image" "debian" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

# Image built by run.sh (must exist locally)
data "docker_image" "app" {
  name = "net2008-pa3:1.0"
}

# Runs once: summarises the log into /out, then exits.
# must_run = false tells Terraform that exiting is success.
resource "docker_container" "app" {
  name     = "pa3-app"
  image    = data.docker_image.app.id
  command  = ["/data/access.log", "/out"]
  must_run = false

  networks_advanced {
    name = docker_network.pa3.name
  }

  volumes {
    volume_name    = docker_volume.out.name
    container_path = "/out"
  }

  volumes {
    host_path      = abspath("${path.root}/../data")
    container_path = "/data"
    read_only      = true
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

# Stays running so Ansible can configure it and nginx can serve the report
resource "docker_container" "report" {
  name    = "pa3-report"
  image   = docker_image.debian.image_id
  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.pa3.name
  }

  volumes {
    volume_name    = docker_volume.out.name
    container_path = "/out"
  }

  ports {
    internal = 80
    external = var.report_port
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}
