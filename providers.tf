###########################################
#Version definition - Terraform - Providers
###########################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      configuration_aliases = [aws.project]
      source                = "hashicorp/aws"
      version               = ">=4.31.0"
    }
  }
}