variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "redis_auth_token" {
  description = "Auth token for Redis"
  type        = string
  sensitive   = true
}
