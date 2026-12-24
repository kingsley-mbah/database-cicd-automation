terraform {
  required_version = ">= 1.6, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "aurora" {
  source                    = "./modules/aurora"
  cluster_name              = var.cluster_name
  engine_version            = var.engine_version
  subnet_group_name         = var.subnet_group_name
  security_group_ids        = var.security_group_ids
  final_snapshot_identifier = var.final_snapshot_identifier
  instance_class            = var.instance_class
  deletion_protection       = var.deletion_protection
  environment               = var.environment
}

output "writer_endpoint" {
  value = module.aurora.writer_endpoint
}

output "master_secret_arn" {
  value = module.aurora.master_secret_arn
}
