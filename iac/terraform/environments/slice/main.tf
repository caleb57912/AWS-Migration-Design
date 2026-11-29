locals {
  name = "bayou-slice"
  azs  = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

module "network" {
  source                  = "../../modules/network"
  name                    = local.name
  cidr_block              = "10.10.0.0/16"
  azs                     = local.azs
  attach_internet_gateway = true
}

module "security" {
  source           = "../../modules/security"
  name             = local.name
  enable_guardduty = var.enable_guardduty
}

module "storage" {
  source      = "../../modules/storage"
  name        = local.name
  kms_key_arn = module.security.kms_key_arn
}

module "compute" {
  source     = "../../modules/compute"
  name       = local.name
  vpc_id     = module.network.vpc_id
  vpc_cidr   = module.network.vpc_cidr
  subnet_ids = module.network.app_subnet_ids
}

module "database" {
  source      = "../../modules/database"
  name        = local.name
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.data_subnet_ids
  azs         = slice(local.azs, 0, 2)
  app_sg_id   = module.compute.app_sg_id
  kms_key_arn = module.security.kms_key_arn
}

module "edge" {
  source       = "../../modules/edge"
  name         = local.name
  alb_arn      = module.compute.alb_arn
  alb_dns_name = module.compute.alb_dns_name
  alb_sg_id    = module.compute.alb_sg_id
  vpc_id       = module.network.vpc_id

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}
