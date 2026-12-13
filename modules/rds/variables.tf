variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
}

variable "db_subnet_group_name" {
  description = "DB subnet group name from VPC module (Private DB Subnets)"
  type        = string
}

variable "rds_security_group_id" {
  description = "Security group ID for RDS from Security module"
  type        = string
}

variable "db_name" {
  description = "Initial database name for orders service"
  type        = string
  default     = "orders"
}

variable "db_username" {
  description = "Master username for PostgreSQL"
  type        = string
  default     = "orders_admin"
}

variable "instance_class" {
  description = "RDS instance size"
  type        = string
  default     = "db.t3.micro"
}
variable "allocated_storage" {
  description = "Allocated storage in GB for RDS"
  type        = number
  default     = "20"
}