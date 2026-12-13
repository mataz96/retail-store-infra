module "vpc" {
  source = "../../modules/vpc"

  project_name            = var.project_name
  environment             = var.environment
  cluster_name            = var.cluster_name
  vpc_cidr                = var.vpc_cidr
  public_subnet_cidrs     = var.public_subnet_cidrs
  private_db_subnet_cidrs = var.private_db_subnet_cidrs
  availability_zones      = var.availability_zones
}

module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  environment  = var.environment
  cluster_name = var.cluster_name
  vpc_id       = module.vpc.vpc_id
}

module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
  environment  = var.environment
}
module "rds" {
  source = "../../modules/rds"

  project_name          = var.project_name
  environment           = var.environment
  db_subnet_group_name  = module.vpc.db_subnet_group_name
  rds_security_group_id = module.security.rds_security_group_id
}
module "serverless" {
  source = "../../modules/serverless"

  project_name = var.project_name
  environment  = var.environment
}
module "eks" {
  source = "../../modules/eks"

  project_name              = var.project_name
  environment               = var.environment
  cluster_name              = var.cluster_name
  cluster_version           = var.cluster_version
  public_subnet_ids         = module.vpc.public_subnet_ids
  cluster_security_group_id = module.security.cluster_security_group_id
  node_security_group_id    = module.security.node_security_group_id
  node_instance_type        = var.node_instance_type
  node_desired_size         = var.node_desired_size
  node_min_size             = var.node_min_size
  node_max_size             = var.node_max_size
  node_disk_size            = var.node_disk_size
  rds_secret_arn            = module.rds.secret_arn
  dynamodb_table_arn        = module.serverless.dynamodb_table_arn
}
module "waf" {
  source = "../../modules/waf"

  project_name = var.project_name
  environment  = var.environment
  rate_limit   = var.waf_rate_limit
}