output "vpc_details" {
  value = "Default VPC ID: ${data.aws_vpc.default.id}"
}

output "subnet_ids" {
  value = data.aws_subnets.default.ids
}


output "alb_dns_name_and_url" {
  value = "ALB DNS (${aws_lb.app_alb.name}): ${aws_lb.app_alb.dns_name}"
}

output "load_balancer_arn" {
  value = "ALB ARN: ${aws_lb.app_alb.arn}"
} 

output "target_group_details" {
  value = "Target Group ARN: ${aws_lb_target_group.app_tg.arn}"
}

output "listener_details" {
  value = "Listener ARN (Port ${var.app_port} on ${aws_lb.app_alb.name}): ${aws_lb_listener.app_listener.arn}"
}



output "asg_name_and_id" {
  value = "ASG Name: ${aws_autoscaling_group.app_asg.name}"
}

output "launch_template_name_and_id" {
  value = "Launch Template ID (${aws_launch_template.app_lt.name}): ${aws_launch_template.app_lt.id}"
}


output "sns_topic_details" {
  description = "The SNS Topic used for ASG notifications"
  value       = "SNS Topic ARN: ${aws_sns_topic.asg_updates.arn}"
}

output "sns_subscription_email" {
  description = "The email address subscribed to the SNS topic"
  value       = "Subscribed Email: ${var.operator_email} (Check inbox to confirm!)"
}

output "cloudwatch_alarm_high_cpu" {
  description = "Details for the High CPU Alarm"
  value       = "Alarm Name: ${aws_cloudwatch_metric_alarm.high_cpu_alarm.alarm_name} | Threshold: > ${aws_cloudwatch_metric_alarm.high_cpu_alarm.threshold}%"
}

output "cloudwatch_alarm_low_cpu" {
  description = "Details for the Low CPU Alarm"
  value       = "Alarm Name: ${aws_cloudwatch_metric_alarm.low_cpu_alarm.alarm_name} | Threshold: < ${aws_cloudwatch_metric_alarm.low_cpu_alarm.threshold}%"
}

output "scaling_policies" {
  description = "The Auto Scaling Policies attached to the alarms"
  value = {
    scale_out = "Policy: ${aws_autoscaling_policy.scale_out_policy.name} (Adds 1 instance)"
    scale_in  = "Policy: ${aws_autoscaling_policy.scale_in_policy.name} (Removes 1 instance)"
  }
}