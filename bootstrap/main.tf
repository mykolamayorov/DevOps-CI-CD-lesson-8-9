terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

module "s3_backend" {
  source = "../modules/s3-backend"

  bucket_name = "devops-cicd-lesson-8-9-terraform-state-322405785915"
  table_name  = "terraform-locks"
}
