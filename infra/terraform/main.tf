terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.25"
    }
  }
}

provider "aws" {
  region     = var.aws_region
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
}
module "cognito" {
  source     = "./modules/cognito"
  name       = var.name
  aws_region = var.aws_region
  count      = var.use_cognito ? 1 : 0
}

# Estos proveedores kubernetes/helm se configuran tras crear el cluster (opcional)
# provider "kubernetes" {
#   host                   = module.eks.cluster_endpoint
#   cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
#   token                  = data.aws_eks_cluster_auth.this.token
# }

module "vpc" {
  source              = "./modules/vpc"
  name                = var.name
  cidr_block          = var.vpc_cidr
  azs                 = var.azs
}

module "eks" {
  source             = "./modules/eks"
  name               = var.name
  cluster_version    = var.eks_version
  subnet_ids_private = module.vpc.private_subnet_ids
  subnet_ids_public  = module.vpc.public_subnet_ids
}

module "ecr" {
  source = "./modules/ecr"
  repos  = var.ecr_repos
}

module "messaging" {
  source = "./modules/messaging"
  name   = var.name
}

module "cloudmap" {
  source = "./modules/cloudmap"
  name   = var.name
  vpc_id = module.vpc.vpc_id
}

module "apigw" {
  source        = "./modules/apigw"
  name          = var.name
  domain_name   = var.apigw_domain_name
  jwt_issuer    = var.use_cognito ? module.cognito[0].issuer : var.jwt_issuer
  jwt_audience  = var.use_cognito ? [module.cognito[0].client_id] : var.jwt_audience
}

output "eks_cluster_name" { value = module.eks.cluster_name }
output "eks_cluster_endpoint" { value = module.eks.cluster_endpoint }
output "ecr_repos" { value = module.ecr.repo_urls }
