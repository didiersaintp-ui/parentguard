# SQS and SNS for Messaging and Notifications

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# KMS Key for SQS/SNS encryption
resource "aws_kms_key" "messaging" {
  description             = "KMS key for SQS/SNS encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow SNS to use the key"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow CloudWatch to use the key"
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.tags
}

data "aws_caller_identity" "current" {}

# SNS Topics
resource "aws_sns_topic" "topics" {
  for_each = var.sns_topics

  name              = each.value.name
  display_name      = each.value.display_name
  kms_master_key_id = aws_kms_key.messaging.id

  tags = merge(
    var.tags,
    {
      Name = each.value.name
    }
  )
}

# SNS Topic Policies
resource "aws_sns_topic_policy" "topics" {
  for_each = var.sns_topics

  arn = aws_sns_topic.topics[each.key].arn

  policy = each.value.policy != null ? each.value.policy : jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = ["cloudwatch.amazonaws.com", "events.amazonaws.com"]
        }
        Action   = "SNS:Publish"
        Resource = aws_sns_topic.topics[each.key].arn
      }
    ]
  })
}

# SQS Queues
resource "aws_sqs_queue" "queues" {
  for_each = var.sqs_queues

  name                       = each.value.name
  delay_seconds              = each.value.delay_seconds
  max_message_size           = each.value.max_message_size
  message_retention_seconds  = each.value.message_retention_seconds
  receive_wait_time_seconds  = each.value.receive_wait_time_seconds
  visibility_timeout_seconds = each.value.visibility_timeout_seconds

  # Enable server-side encryption
  sqs_managed_sse_enabled = false
  kms_master_key_id       = aws_kms_key.messaging.id
  kms_data_key_reuse_period_seconds = 300

  # Dead letter queue
  redrive_policy = each.value.max_receive_count != null ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = each.value.max_receive_count
  }) : null

  tags = merge(
    var.tags,
    {
      Name = each.value.name
    }
  )
}

# Dead Letter Queues
resource "aws_sqs_queue" "dlq" {
  for_each = {
    for k, v in var.sqs_queues : k => v if v.max_receive_count != null
  }

  name                      = "${each.value.name}-dlq"
  message_retention_seconds = 1209600 # 14 days

  sqs_managed_sse_enabled = false
  kms_master_key_id       = aws_kms_key.messaging.id
  kms_data_key_reuse_period_seconds = 300

  tags = merge(
    var.tags,
    {
      Name = "${each.value.name}-dlq"
    }
  )
}

# SNS to SQS Subscriptions
resource "aws_sns_topic_subscription" "sqs_subscriptions" {
  for_each = {
    for sub in var.sns_sqs_subscriptions : "${sub.topic_key}-${sub.queue_key}" => sub
  }

  topic_arn = aws_sns_topic.topics[each.value.topic_key].arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.queues[each.value.queue_key].arn

  filter_policy = each.value.filter_policy
}

# SQS Queue Policies for SNS
resource "aws_sqs_queue_policy" "sns_access" {
  for_each = {
    for sub in var.sns_sqs_subscriptions : sub.queue_key => sub...
  }

  queue_url = aws_sqs_queue.queues[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.queues[each.key].arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = [
              for sub in each.value : aws_sns_topic.topics[sub.topic_key].arn
            ]
          }
        }
      }
    ]
  })
}

# CloudWatch Alarms for SQS
resource "aws_cloudwatch_metric_alarm" "queue_depth" {
  for_each = var.sqs_queues

  alarm_name          = "${each.value.name}-queue-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = "300"
  statistic           = "Average"
  threshold           = each.value.alarm_threshold != null ? each.value.alarm_threshold : 1000
  alarm_description   = "Queue depth for ${each.value.name}"
  alarm_actions       = var.alarm_actions

  dimensions = {
    QueueName = each.value.name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "dlq_depth" {
  for_each = {
    for k, v in var.sqs_queues : k => v if v.max_receive_count != null
  }

  alarm_name          = "${each.value.name}-dlq-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = "60"
  statistic           = "Average"
  threshold           = "1"
  alarm_description   = "Messages in DLQ for ${each.value.name}"
  alarm_actions       = var.alarm_actions
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = "${each.value.name}-dlq"
  }

  tags = var.tags
}
