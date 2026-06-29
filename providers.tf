terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc07"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "5.50.0"
    }
  }
}

provider "proxmox" {
  pm_api_url      = var.proxmox_api_url
  pm_user         = var.pm_user
  pm_password     = var.pm_password
  pm_tls_insecure = true
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  s3_use_path_style           = true

  # Reroute all AWS SDK calls to the local LocalStack container
  endpoints {
    s3           = "http://192.168.1.200:4566"
    ec2          = "http://192.168.1.200:4566"
    iam          = "http://192.168.1.200:4566"
    lambda       = "http://192.168.1.200:4566"
    sts          = "http://192.168.1.200:4566"
    apigateway   = "http://192.168.1.200:4566"
    apigatewayv2 = "http://192.168.1.200:4566"
    dynamodb     = "http://192.168.1.200:4566"
  }
}
