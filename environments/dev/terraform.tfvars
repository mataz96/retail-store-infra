aws_region   = "us-east-1"
project_name = "retail-store"
environment  = "dev"
cluster_name = "retail-store-dev"

vpc_cidr                = "10.10.0.0/16"
public_subnet_cidrs     = ["10.10.1.0/24", "10.10.2.0/24"]
private_db_subnet_cidrs = ["10.10.11.0/24", "10.10.12.0/24"]
availability_zones      = ["us-east-1a", "us-east-1b"]
cluster_version         = "1.37"
node_instance_type      = "m7i-flex.large"
node_desired_size       = 2
node_min_size           = 1
node_max_size           = 3
node_disk_size          = 30
waf_rate_limit          = 1000