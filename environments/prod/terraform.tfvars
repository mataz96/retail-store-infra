aws_region   = "us-east-1"
project_name = "retail-store"
environment  = "prod"
cluster_name = "retail-store-prod"

vpc_cidr                = "10.20.0.0/16"
public_subnet_cidrs     = ["10.20.1.0/24", "10.20.2.0/24"]
private_db_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
availability_zones      = ["us-east-1a", "us-east-1b"]

cluster_version    = "1.37"
node_instance_type = "m7i-flex.large"
node_desired_size  = 3
node_min_size      = 2
node_max_size      = 5
node_disk_size     = 50

waf_rate_limit = 2000