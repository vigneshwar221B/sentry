module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.8.0"

  name                            = local.name
  kubernetes_version              = "1.33"
  endpoint_private_access = true
  endpoint_public_access  = true

  addons = {
    kube-proxy = {
      most_recent = true
    }

    coredns = {
      most_recent = true
    }

    vpc-cni = {
      most_recent    = true
      before_compute = true
    }

    aws-ebs-csi-driver = {
      most_recent              = true
      service_account_role_arn = aws_iam_role.ebs_csi_driver.arn
    }
  }

  enabled_log_types              = ["audit", "api", "authenticator", "controllerManager", "scheduler"]
  cloudwatch_log_group_retention_in_days = 90

  create_kms_key = true

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets

  security_group_additional_rules = {
    egress_nodes_ephemeral_ports_tcp = {
      description                = "To node 1025-65535"
      protocol                   = "tcp"
      from_port                  = 1025
      to_port                    = 65535
      type                       = "egress"
      source_node_security_group = true
    }
  }

  node_security_group_additional_rules = {
    ingress_self_all = {
      description = "Node to node all ports/protocols"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      self        = true
    }
    egress_all = {
      description      = "Node all egress"
      protocol         = "-1"
      from_port        = 0
      to_port          = 0
      type             = "egress"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  }

  node_security_group_tags = {
    "kubernetes.io/cluster/${local.name}" = null
  }

  eks_managed_node_groups = {
    default = {
      name                  = "${local.name}-ng-default"
      instance_types        = ["t3.large"]
      desired_size          = local.eks_number_of_nodes
      min_size              = format("%.0f", local.eks_number_of_nodes / 2)
      max_size              = (local.eks_number_of_nodes * 2)
      create_security_group = false
      labels = {
        "node-group/name" = "default"
      }
      force_update = false
    }
  }
}

data "aws_eks_cluster_auth" "sentry" {
  name = module.eks.cluster_name
}

module "eks_lb_controller" {
  source  = "DNXLabs/eks-lb-controller/aws"
  version = "0.11.0"

  cluster_name                     = module.eks.cluster_name
  cluster_identity_oidc_issuer     = module.eks.cluster_oidc_issuer_url
  cluster_identity_oidc_issuer_arn = module.eks.oidc_provider_arn

  helm_chart_name    = "aws-load-balancer-controller"
  helm_chart_repo    = "https://aws.github.io/eks-charts"
  helm_chart_version = "1.10.1"

  settings = {
    enableCertManager = true
    region            = var.aws_region
    vpcId             = module.vpc.vpc_id
    image = {
      repository = "602401143452.dkr.ecr.${var.aws_region}.amazonaws.com/amazon/aws-load-balancer-controller"
    }
    externalManagedTags = local.tags
  }

  depends_on = [
    helm_release.cert_manager
  ]
}
