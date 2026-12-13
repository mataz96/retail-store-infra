output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "db_subnet_group_name" {
  value = module.vpc.db_subnet_group_name
}
output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}
output "rds_endpoint" {
  value = module.rds.db_endpoint
}

output "rds_secret_arn" {
  value = module.rds.secret_arn
}
output "dynamodb_table_name" {
  value = module.serverless.dynamodb_table_name
}

output "lambda_function_name" {
  value = module.serverless.lambda_function_name
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "alb_controller_role_arn" {
  value = module.eks.alb_controller_role_arn
}

output "external_secrets_role_arn" {
  value = module.eks.external_secrets_role_arn
}

output "cart_service_role_arn" {
  value = module.eks.cart_service_role_arn
}

output "waf_acl_arn" {
  value = module.waf.waf_acl_arn
}