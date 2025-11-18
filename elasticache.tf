module "elasticache" {
  source  = "terraform-aws-modules/elasticache/aws"
  version = "1.10.3"

  replication_group_id = "${local.name}-valkey-replication-group"

  engine         = "valkey"
  engine_version = "7.2"
  node_type      = "cache.t4g.small"

  transit_encryption_enabled = true
  auth_token                 = data.aws_secretsmanager_secret_version.redis_auth.secret_string
  maintenance_window         = "sun:05:00-sun:09:00"
  apply_immediately          = true

  vpc_id = module.vpc.vpc_id

  security_group_rules = {
    ingress_redis = {
      description = "Allow from VPC CIDR"
      type        = "ingress"
      from_port   = 6379
      to_port     = 6379
      protocol    = "tcp"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }

    egress_all = {
      description = "Allow all outbound traffic"
      type        = "egress"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  subnet_group_name        = "${local.name}-valkey-subnet-group"
  subnet_group_description = "Valkey subnet group"
  subnet_ids               = module.vpc.private_subnets

  create_parameter_group      = true
  parameter_group_name        = "${local.name}-valkey-params"
  parameter_group_family      = "valkey7"
  parameter_group_description = "Valkey parameter group"
  parameters = [
    {
      name  = "latency-tracking"
      value = "yes"
    }
  ]
}
