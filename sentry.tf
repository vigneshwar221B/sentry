resource "kubernetes_namespace" "sentry" {
  metadata {
    name = "sentry"
  }
}

resource "helm_release" "sentry" {
  name       = "sentry"
  repository = "https://sentry-kubernetes.github.io/charts"
  chart      = "sentry"

  namespace        = kubernetes_namespace.sentry.metadata[0].name
  create_namespace = true
  version          = "27.6.1"
  timeout          = 1000
  atomic           = true

  values = [
    templatefile(
      "${path.module}/templates/helm-sentry-values.yaml",
      {
        s3_bucket_name     = module.sentry_filestore_bucket.s3_bucket_id
        aws_region         = var.aws_region
        sentry_sa_role_arn = aws_iam_role.sentry_sa_role.arn

        postgres_endpoint = module.aurora.cluster_endpoint
        postgres_port     = local.postgres_port
        postgres_user     = "sentryadmin"
        postgres_password = jsondecode(data.aws_secretsmanager_secret_version.aurora_master.secret_string)["password"]

        redis_endpoint = module.elasticache.replication_group_primary_endpoint_address
        redis_port     = 6379
        redis_password = data.aws_secretsmanager_secret_version.redis_auth.secret_string
      }
    )
  ]

  # Wait for all resources
  #   wait = true

  depends_on = [
    module.sentry_filestore_bucket,
    aws_iam_role_policy_attachment.attach
  ]
}

