variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for EKS"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs where EKS nodes run"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "Security group ID for EKS control plane"
  type        = string
}

variable "node_security_group_id" {
  description = "Security group ID for EKS worker nodes"
  type        = string
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
}

variable "node_disk_size" {
  description = "EBS root volume size in GB for worker nodes"
  type        = number
}

variable "rds_secret_arn" {
  description = "Secrets Manager ARN for RDS credentials (used by External Secrets IRSA)"
  type        = string
}

variable "dynamodb_table_arn" {
  description = "DynamoDB carts table ARN (used by Cart Service IRSA)"
  type        = string
}