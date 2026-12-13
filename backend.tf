terraform {
  backend "s3" {
    bucket         = "devops-cicd-lesson-8-9-terraform-state-322405785915"
    key            = "lesson-8-9/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
