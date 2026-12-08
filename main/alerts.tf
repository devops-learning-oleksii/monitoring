data "aws_caller_identity" "account" {
}

resource "aws_cloudwatch_metric_alarm" "CPU" {
  for_each = { for k, v in aws_instance.httpd : k => v }

  alarm_name          = "[HIGH]-[CPUUtilization]-${each.value.id}-${data.aws_caller_identity.account.account_id}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = each.value.id
  }

  alarm_actions = [data.aws_sns_topic.email.arn]
}

resource "aws_cloudwatch_metric_alarm" "RAM" {
  for_each = { for k, v in aws_instance.httpd : k => v }

  alarm_name          = "[HIGH]-[RAM]-${each.value.id}-${data.aws_caller_identity.account.account_id}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "mem_used_percent"
  namespace           = "CWAgent"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = each.value.id
  }

  alarm_actions = [data.aws_sns_topic.email.arn]
}

resource "aws_cloudwatch_metric_alarm" "Disk" {
  for_each = { for k, v in aws_instance.httpd : k => v }

  alarm_name          = "[HIGH]-[Disk]-${each.value.id}-${data.aws_caller_identity.account.account_id}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "disk_used_percent"
  namespace           = "CWAgent"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = each.value.id
  }

  alarm_actions = [data.aws_sns_topic.email.arn]
}

resource "aws_cloudwatch_log_metric_filter" "access_error" {
  name           = "httpd-access-error"
  log_group_name = "/app/access_log"

  pattern = "?error ?ERROR ?Exception"

  metric_transformation {
    name          = "ErrorTextCount"
    namespace     = "CustomLogMetrics"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "access_error" {

  alarm_name          = "[URGENT]-[HTTPD]-[/app/access_log]"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "ErrorTextCount"
  namespace           = "CustomLogMetrics"
  period              = 300
  statistic           = "Average"
  threshold           = 0

  alarm_actions = [data.aws_sns_topic.email.arn]
}

######################################################

resource "aws_cloudwatch_alarm_mute_rule" "maintenance" {
  name        = "maintenance"
  description = "mute every Sunday at 10 AM"

  rule {
    schedule {
      duration   = "PT2H"
      expression = "cron(0 10 * * 0)"
      timezone   = "Europe/Kyiv"
    }
  }

  mute_targets {
    alarm_names = flatten([
      values(aws_cloudwatch_metric_alarm.CPU)[*].alarm_name,
      values(aws_cloudwatch_metric_alarm.RAM)[*].alarm_name,
      values(aws_cloudwatch_metric_alarm.Disk)[*].alarm_name
    ])
  }
}



# resource "aws_cloudwatch_ala" "name" {

# }