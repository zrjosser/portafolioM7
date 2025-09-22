resource "aws_sns_topic" "pagos" {
  name = "${var.name}-pagos"
}

resource "aws_sqs_queue" "notificaciones" {
  name                      = "${var.name}-notificaciones"
  message_retention_seconds = 345600
}

resource "aws_sns_topic_subscription" "sqs" {
  topic_arn = aws_sns_topic.pagos.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.notificaciones.arn
}

data "aws_iam_policy_document" "sqs_policy" {
  statement {
    sid    = "AllowSNSToSend"
    effect = "Allow"
    principals { type = "*" identifiers = ["*"] }
    actions = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.notificaciones.arn]
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.pagos.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "notificaciones" {
  queue_url = aws_sqs_queue.notificaciones.id
  policy    = data.aws_iam_policy_document.sqs_policy.json
}

output "sns_topic_arn" { value = aws_sns_topic.pagos.arn }
output "sqs_queue_url" { value = aws_sqs_queue.notificaciones.id }
