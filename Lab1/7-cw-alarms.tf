# TODO create alarm for db connection errors
resource "aws_cloudwatch_metric_alarm" "lab1_db_connection_errors_alarm" {
  alarm_name          = "${local.name_tag}-db-connection-errors-alarm"
  alarm_description   = "Alarm when there are more than 3 connection errors within 5 minutes"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "DBConnectionErrors"
  namespace           = "Lab/RDSApp"
  period              = 300
  statistic           = "Sum"
  threshold           = 3
  treat_missing_data  = "notBreaching" # this way when we don't send data the alarm won't go into or stay in the alarm state

  alarm_actions = [aws_sns_topic.lab1_db_alarms_topic.arn]

  tags = {
    Name = "${local.name_tag}-alarm-db-fail"
  }

}

# TODO create subscription to send alarm to email (must confirm subscription in email)
resource "aws_sns_topic" "lab1_db_alarms_topic" {
  name = "${local.name_tag}-db-alarms-topic"
}

resource "aws_sns_topic_subscription" "lab1_db_alarm_subscription" {
  topic_arn = aws_sns_topic.lab1_db_alarms_topic.arn
  protocol  = "email"
  endpoint  = var.sns_email_endpoint
}
