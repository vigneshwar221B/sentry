module "sentry_filestore_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"

  bucket = "${local.name}-sentry-filestore"

  block_public_policy = true
  versioning = {
    enabled = true
  }

  # policy = jsonencode({
  #   Version = "2012-10-17"
  #   Statement = [
  #     {
  #       Sid    = "AllowSentryBackendAccess"
  #       Effect = "Allow"
  #       Principal = {
  #         AWS = aws_iam_role.sentry_sa_role.arn
  #       }
  #       Action = [
  #         "s3:GetObject",
  #         "s3:PutObject",
  #         "s3:DeleteObject",
  #         "s3:ListBucket"
  #       ]
  #       Resource = [
  #         "arn:aws:s3:::${local.name}-sentry-filestore",
  #         "arn:aws:s3:::${local.name}-sentry-filestore/*"
  #       ]
  #     }
  #   ]
  # })
}

resource "aws_iam_role" "sentry_sa_role" {
  name = "${local.name}-sentry-filestore-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Federated = module.eks.oidc_provider_arn
        },
        Action = "sts:AssumeRoleWithWebIdentity"
      }
    ]
  })
}

resource "aws_iam_policy" "sentry_s3_policy" {
  name = "${local.name}-sentry-filestore-policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${local.name}-sentry-filestore",
          "arn:aws:s3:::${local.name}-sentry-filestore/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.sentry_sa_role.name
  policy_arn = aws_iam_policy.sentry_s3_policy.arn
}
