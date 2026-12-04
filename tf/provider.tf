terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "amarri-tf-state-920357261813-us-east-2-an"
    key    = "hpp.tfstate"
    region = "us-east-2"
  }
}

data "aws_region" "current" {}

provider "aws" {
  region = "us-east-2"
}

################
# Kubernetes Provider
################
