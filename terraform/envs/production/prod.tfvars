aws_region        = "ap-southeast-1"
environment       = "production"
cluster_name      = "production-cluster"
vpc_cidr_block    = "10.0.0.0/16"
az_count          = 3
enable_nat_per_az = false

cluster_version     = "1.34"
node_instance_types = ["t3.small"]
node_capacity_type  = "ON_DEMAND"
node_min_size       = 2
node_max_size       = 4
node_desired_size   = 2
public_access_cidrs = "58.187.40.84/32"

app_log_retention_days      = 14
install_observability_addon = true

cognito_create_test_user = true