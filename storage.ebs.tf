locals {
  aws_ebs_csi_driver = "ebs.csi.aws.com"
}

data "kubernetes_storage_class_v1" "gp2" {
  metadata {
    name = "gp2"
  }

  depends_on = [module.eks]
}

resource "kubernetes_storage_class_v1" "gp2_retain" {
  metadata {
    name = "gp2-retain"
  }
  reclaim_policy      = "Retain"
  storage_provisioner = local.aws_ebs_csi_driver
  parameters = {
    "fsType" = "ext4"
    "type"   = "gp2"
  }
  volume_binding_mode = "WaitForFirstConsumer"

  depends_on = [module.eks]
}

resource "kubernetes_storage_class_v1" "gp2_immediate" {
  metadata {
    name = "gp2-immediate"

    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }
  reclaim_policy      = "Retain"
  storage_provisioner = local.aws_ebs_csi_driver
  parameters = {
    "fsType" = "ext4"
    "type"   = "gp2"
  }
  volume_binding_mode = "Immediate"

  depends_on = [module.eks]
}

resource "aws_iam_policy" "ebs_csi_driver" {
  name   = "AmazonEKS_EBS_CSI_Driver_Policy_${title(local.name)}"
  policy = file("${path.module}/templates/aws-ebs-csi-driver-iam-policy.json")
}

resource "aws_iam_role" "ebs_csi_driver" {
  name = "AmazonEKS_EBS_CSI_Driver_Role_${title(local.name)}"
  assume_role_policy = templatefile(
    "${path.module}/templates/aws-ebs-csi-driver-iam-role.json",
    {
      oidc_provider_arn = module.eks.oidc_provider_arn,
      oidc_provider     = module.eks.oidc_provider,
    }
  )
}

resource "aws_iam_role_policy_attachment" "ebs_csi_driver" {
  role       = aws_iam_role.ebs_csi_driver.name
  policy_arn = aws_iam_policy.ebs_csi_driver.arn
}
