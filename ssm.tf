// REDIS
resource "aws_secretsmanager_secret" "redis_auth" {
  name = "${local.name}-redis-auth"
}

resource "aws_secretsmanager_secret_version" "redis_auth_v" {
  secret_id     = aws_secretsmanager_secret.redis_auth.id
  secret_string = random_password.redis_auth.result
}

resource "random_password" "redis_auth" {
  length  = 32
  special = false
}
