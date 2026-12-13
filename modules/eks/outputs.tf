output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "alb_controller_role_arn" {
  description = "IRSA Role ARN for AWS Load Balancer Controller"
  value       = aws_iam_role.alb_controller.arn
}

output "external_secrets_role_arn" {
  description = "IRSA Role ARN for External Secrets Operator"
  value       = aws_iam_role.external_secrets.arn
}

output "cart_service_role_arn" {
  description = "IRSA Role ARN for Cart microservice"
  value       = aws_iam_role.cart_service.arn
}