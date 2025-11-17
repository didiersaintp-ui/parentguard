# ParentGuard Production Environment
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "parentguard-terraform-state-prod"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "parentguard-terraform-locks"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Environment = "production"
      Project     = "ParentGuard"
      ManagedBy   = "Terraform"
    }
  }
}

locals {
  environment = "prod"
  cluster_name = "parentguard-prod"

  common_tags = {
    Environment = local.environment
    Project     = "ParentGuard"
    ManagedBy   = "Terraform"
  }
}

# Networking
module "networking" {
  source = "../../modules/networking"

  environment        = local.environment
  region             = var.region
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
  cluster_name       = local.cluster_name

  enable_nat_gateway     = true
  enable_flow_logs       = true
  enable_transit_gateway = false

  tags = local.common_tags
}

# EKS Cluster
module "eks" {
  source = "../../modules/eks"

  cluster_name       = local.cluster_name
  cluster_version    = "1.28"
  vpc_id             = module.networking.vpc_id
  private_subnet_ids = module.networking.private_subnet_ids
  public_subnet_ids  = module.networking.public_subnet_ids

  enable_public_access = true
  public_access_cidrs  = ["0.0.0.0/0"]  # Restrict in production

  general_node_group_size = {
    min     = 3
    max     = 50
    desired = 10
  }

  enable_high_memory_nodes = true
  high_memory_node_group_size = {
    min     = 1
    max     = 10
    desired = 2
  }

  enable_spot_instances = true
  spot_node_group_size = {
    min     = 2
    max     = 20
    desired = 5
  }

  tags = local.common_tags
}

# RDS PostgreSQL
module "rds" {
  source = "../../modules/rds"

  identifier     = "parentguard-prod-db"
  database_name  = "parentguard"
  engine_version = "15.4"
  instance_class = "db.r6g.2xlarge"

  allocated_storage = 500
  multi_az          = true

  vpc_id                 = module.networking.vpc_id
  subnet_ids             = module.networking.database_subnet_ids
  eks_security_group_id  = module.eks.node_security_group_id

  backup_retention_period = 30
  deletion_protection     = true

  replica_count         = 2
  replica_instance_class = "db.r6g.xlarge"

  tags = local.common_tags
}

# ElastiCache Redis
module "redis" {
  source = "../../modules/redis"

  cluster_id              = "parentguard-prod-redis"
  node_type               = "cache.r6g.xlarge"
  cluster_mode_enabled    = true
  num_node_groups         = 3
  replicas_per_node_group = 2
  multi_az_enabled        = true

  vpc_id                 = module.networking.vpc_id
  subnet_ids             = module.networking.database_subnet_ids
  eks_security_group_id  = module.eks.node_security_group_id

  auth_token_enabled = true
  auth_token         = var.redis_auth_token

  tags = local.common_tags
}

# S3 Buckets
module "data_bucket" {
  source = "../../modules/s3"

  bucket_name        = "parentguard-prod-data"
  versioning_enabled = true

  lifecycle_rules = [
    {
      id      = "archive-old-data"
      enabled = true
      prefix  = "telemetry/"
      transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        },
        {
          days          = 90
          storage_class = "GLACIER"
        }
      ]
      noncurrent_version_transitions = [
        {
          days          = 30
          storage_class = "GLACIER"
        }
      ]
      expiration_days                    = 365
      noncurrent_version_expiration_days = 90
    }
  ]

  tags = local.common_tags
}

# SQS/SNS
module "messaging" {
  source = "../../modules/sqs-sns"

  sns_topics = {
    alerts = {
      name         = "parentguard-prod-alerts"
      display_name = "ParentGuard Production Alerts"
      policy       = null
    }
  }

  sqs_queues = {
    telemetry = {
      name                       = "parentguard-prod-telemetry"
      delay_seconds              = 0
      max_message_size           = 262144
      message_retention_seconds  = 1209600
      receive_wait_time_seconds  = 10
      visibility_timeout_seconds = 300
      max_receive_count          = 3
      alarm_threshold            = 10000
    }
  }

  tags = local.common_tags
}

# Outputs
output "vpc_id" {
  value = module.networking.vpc_id
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "rds_endpoint" {
  value     = module.rds.db_instance_endpoint
  sensitive = true
}

output "redis_endpoint" {
  value     = module.redis.redis_configuration_endpoint
  sensitive = true
}
