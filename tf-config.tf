terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.0"
    }

    # usado para crear recursos de tipo null_resource y hacer pre-checks, asegurando que la configuración es correcta antes de ejecutar o crear nada
    null = {
      source = "hashicorp/null"
      version = "~> 3.2"
    }

    # usado para la gestion de las fechas en que los recursos son creados o modificados
    time = {
      source = "hashicorp/time"
      version = "~> 0.14"
    }
  }
  
  required_version = "~> 1.0"
}