variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
}

variable "services" {
  description = "List of microservice names to create ECR repositories for"
  type        = list(string)
  default     = ["ui", "catalog", "checkout", "cart", "orders"]
}