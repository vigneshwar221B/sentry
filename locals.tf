locals {
  name = "sentry-${var.environment}"

  postgres_port = 5432

  eks_number_of_nodes = 7

  tags = merge(
    var.aws_tags,
    {
      Department    = "Engineering"
      Purpose       = "Sentry application on EKS"
      Project       = "Sentry"
      ManagedBy     = "Terraform"
    }
  )
}
