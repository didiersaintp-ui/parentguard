variable "sns_topics" {
  description = "Map of SNS topics to create"
  type = map(object({
    name         = string
    display_name = string
    policy       = string
  }))
  default = {}
}

variable "sqs_queues" {
  description = "Map of SQS queues to create"
  type = map(object({
    name                       = string
    delay_seconds              = number
    max_message_size           = number
    message_retention_seconds  = number
    receive_wait_time_seconds  = number
    visibility_timeout_seconds = number
    max_receive_count          = number
    alarm_threshold            = number
  }))
  default = {}
}

variable "sns_sqs_subscriptions" {
  description = "List of SNS to SQS subscriptions"
  type = list(object({
    topic_key     = string
    queue_key     = string
    filter_policy = string
  }))
  default = []
}

variable "alarm_actions" {
  description = "SNS topic ARNs for alarms"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}
