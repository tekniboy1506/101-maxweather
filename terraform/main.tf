terraform {
  required_version = ">= 1.10.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.36, < 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "network" {
  source = "./modules/network"

  project_name      = "max-weather"
  environment       = var.environment
  cluster_name      = var.cluster_name
  vpc_cidr_block    = var.vpc_cidr_block
  az_count          = var.az_count
  enable_nat_per_az = var.enable_nat_per_az

  tags = {
    Owner = "devops"
  }
}

module "eks" {
  source = "./modules/eks"

  project_name       = "max-weather"
  environment        = var.environment
  cluster_name       = var.cluster_name
  cluster_version    = var.cluster_version
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids

  node_instance_types = var.node_instance_types
  node_capacity_type  = var.node_capacity_type
  node_min_size       = var.node_min_size
  node_max_size       = var.node_max_size
  node_desired_size   = var.node_desired_size

  tags = {
    Owner = "devops"
  }
}

module "secrets" {
  source = "./modules/secrets"

  project_name = "max-weather"
  environment  = var.environment

  recovery_window_in_days = var.secret_recovery_window_days

  tags = {
    Owner = "devops"
  }
}

module "iam" {
  source = "./modules/iam"

  project_name      = "max-weather"
  environment       = var.environment
  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url

  google_api_key_secret_arn = module.secrets.secret_arn

  tags = {
    Owner = "devops"
  }
}

module "dns" {
  source = "./modules/dns"

  project_name = "max-weather"
  environment  = var.environment

  zone_name   = var.dns_zone_name
  record_fqdn = var.app_hostname

  tags = {
    Owner = "devops"
  }
}

module "ecr" {
  source = "./modules/ecr"

  project_name = "max-weather"
  environment  = var.environment

  tags = {
    Owner = "devops"
  }
}

module "cognito" {
  source = "./modules/cognito"

  project_name  = "max-weather"
  environment   = var.environment
  domain_prefix = var.cognito_domain_prefix
  callback_urls = var.cognito_callback_urls

  create_test_user = var.cognito_create_test_user

  tags = {
    Owner = "devops"
  }
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  project_name = "max-weather"
  environment  = var.environment
  # Pass the module output (not var.cluster_name) so Terraform waits for the
  # cluster to actually exist before installing the add-on into it.
  cluster_name              = module.eks.cluster_name
  cloudwatch_agent_role_arn = module.iam.cloudwatch_agent_role_arn

  app_log_retention_days      = var.app_log_retention_days
  install_observability_addon = var.install_observability_addon

  tags = {
    Owner = "devops"
  }
}