variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
}

variable "rate_limit" {
  description = "Maximum requests per 5 minutes from a single IP before blocking"
  type        = number
}