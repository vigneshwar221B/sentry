variable "environment" {
  description = "Deployment environment name (e.g. dev/stage/prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-west-2"
}

variable "aws_profile" {
  description = "AWS CLI/profile name to use with the provider (optional)"
  type        = string
  default     = "dev"
}

variable "aws_tags" {
  description = "A map of tags to add to all resources."
  type        = map(string)
  default     = {}
}
