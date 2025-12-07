terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "tf-state-bucket-dipendra"        
    key            = "single-tier/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-tf-state-lock" 
    encrypt        = true
  }
}

provider "aws" {
  region = var.region
}