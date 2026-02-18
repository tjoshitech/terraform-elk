terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.4.0"
    }
    elasticstack = {
      source  = "elastic/elasticstack"
      version = "~> 0.8"
    }
  }
}
