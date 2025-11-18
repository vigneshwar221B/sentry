module "aurora" {
  source  = "terraform-aws-modules/rds-aurora/aws"
  version = "9.16.1"

  name           = "${local.name}-db"
  engine         = "aurora-postgresql"
  engine_version = "17.4"

  database_name               = "sentry"
  master_username             = "sentryadmin"
  manage_master_user_password = true

  instances = {
    writer = {
      instance_class = "db.r5.large"
    }
    reader = {
      instance_class = "db.r5.large"
    }
  }

  vpc_id                 = module.vpc.vpc_id
  subnets                = module.vpc.private_subnets
  create_db_subnet_group = true

  security_group_rules = {
    postgres_ingress = {
      description = "Allow Postgres from VPC"
      type        = "ingress"
      protocol    = "tcp"
      from_port   = local.postgres_port
      to_port     = local.postgres_port
      cidr_blocks = [module.vpc.vpc_cidr_block]
    }

    all_egress = {
      description = "Allow all outbound traffic"
      type        = "egress"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  create_db_cluster_parameter_group = true
  db_cluster_parameter_group_family = "aurora-postgresql17"
  db_cluster_parameter_group_parameters = [
    {
      name  = "rds.force_ssl"
      value = 1
    },
    {
      name  = "log_min_duration_statement"
      value = 4000
    }
  ]

  enabled_cloudwatch_logs_exports = ["postgresql"]
  create_cloudwatch_log_group     = true

  backup_retention_period = 7
  deletion_protection     = true
  apply_immediately       = true
  skip_final_snapshot     = false
}
