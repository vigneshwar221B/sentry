output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

# output "eks_cluster_id" {
#   value = module.eks.cluster_id
# }

# output "eks_cluster_endpoint" {
#   value = module.eks.cluster_endpoint
# }

# output "postgres_endpoint" {
#   value = aws_rds_cluster.sentry_db.endpoint
# }

# output "redis_primary_endpoint" {
#   value = aws_elasticache_replication_group.redis.primary_endpoint_address
# }

# output "eks_cluster_certificate" {
#   value = module.eks.cluster_certificate_authority_data
# }

# output "rds_cluster_endpoint" {
#   value = aws_rds_cluster.sentry_db.endpoint
# }

# output "redis_endpoint" {
#   value = aws_elasticache_replication_group.redis.primary_endpoint_address
# }

# output "kafka_bootstrap_servers" {
#   value = aws_msk_cluster.sentry.bootstrap_brokers
# }