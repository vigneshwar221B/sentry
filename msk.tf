# module "msk_cluster" {
#   source  = "terraform-aws-modules/msk-kafka-cluster/aws"
#   version = "2.13.0"

#   name                   = local.name
#   kafka_version          = "3.5.1"
#   number_of_broker_nodes = 2

#   broker_node_client_subnets  = module.vpc.private_subnets
#   broker_node_instance_type   = "kafka.m5.large"
#   broker_node_security_groups = [module.msk_sg.security_group_id]
# }

module "msk_sg" {
  source = "terraform-aws-modules/security-group/aws"
  version = "5.3.1"

  name        = "${local.name}-msk-sg"
  description = "Security group for MSK (allow cluster communication)"
  vpc_id      = module.vpc.vpc_id

  ingress_with_cidr_blocks = [
    {
      from_port   = 9092
      to_port     = 9092
      protocol    = "tcp"
      description = "Kafka broker port"
      cidr_blocks = module.vpc.vpc_cidr_block
    }
  ]

  egress_with_cidr_blocks = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = "0.0.0.0/0"
    }
  ]
}
