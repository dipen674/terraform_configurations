
resource "aws_sns_topic" "asg_updates" {
  name = "asg-updates-topic"
}

resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.asg_updates.arn
  protocol  = "email"
  endpoint  = var.operator_email
}

locals {
  target_azs = ["us-east-1a", "us-east-1b"] 
}

resource "aws_sns_topic_policy" "asg_sns_policy" {
  arn = aws_sns_topic.asg_updates.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowASGToPublish"
        Effect    = "Allow"
        Principal = { Service = "autoscaling.amazonaws.com" }
        Action    = "sns:Publish"
        Resource  = aws_sns_topic.asg_updates.arn
      }
    ]
  })
}

resource "aws_autoscaling_notification" "asg_notifications" {
  group_names = [aws_autoscaling_group.app_asg.name]

  notifications = [
    "autoscaling:EC2_INSTANCE_LAUNCH",
    "autoscaling:EC2_INSTANCE_TERMINATE",
    "autoscaling:EC2_INSTANCE_LAUNCH_ERROR",
    "autoscaling:EC2_INSTANCE_TERMINATE_ERROR",
  ]

  topic_arn = aws_sns_topic.asg_updates.arn
}

resource "aws_autoscaling_policy" "scale_out_policy" {
  name                   = "Add-One-Instance-on-High-CPU"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.app_asg.name
  policy_type            = "SimpleScaling"
}

resource "aws_autoscaling_policy" "scale_in_policy" {
  name                   = "Remove-One-Instance-on-Low-CPU"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.app_asg.name
  policy_type            = "SimpleScaling"
}

resource "aws_cloudwatch_metric_alarm" "high_cpu_alarm" {
  alarm_name          = "ASG-ScaleOut-CPU-High"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300" # 5 minutes
  statistic           = "Average"
  threshold           = "70"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app_asg.name
  }

  alarm_description = "This metric monitors ec2 cpu utilization"
  
  alarm_actions     = [aws_autoscaling_policy.scale_out_policy.arn, aws_sns_topic.asg_updates.arn]
}

# Alarm: CPU < 20%
resource "aws_cloudwatch_metric_alarm" "low_cpu_alarm" {
  alarm_name          = "ASG-ScaleIn-CPU-Low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"  
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "20"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app_asg.name
  }

  alarm_description = "This metric monitors low cpu utilization to scale in"
  
  alarm_actions     = [
    aws_autoscaling_policy.scale_in_policy.arn,
    aws_sns_topic.asg_updates.arn
  ]
  ok_actions        = [aws_sns_topic.asg_updates.arn]
}