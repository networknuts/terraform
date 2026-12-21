resource "aws_launch_template" "app" {
  name_prefix   = "${local.name}-web-"
  image_id      = var.ami_id
  instance_type = "t3.micro"

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = compact([aws_security_group.app.id, var.database_client_sg])
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      encrypted             = true
      delete_on_termination = true
      volume_type           = "gp3"
    }
  }

  tag_specifications {
    resource_type = "volume"
    tags          = { Project = var.project, Environment = var.environment, ManagedBy = "Terraform" }
  }
}

resource "aws_autoscaling_group" "app" {
  name_prefix               = "${local.name}-web-"
  min_size                  = 2
  max_size                  = 6
  desired_capacity          = 2
  min_elb_capacity          = 2
  vpc_zone_identifier       = var.network.app
  target_group_arns         = [aws_lb_target_group.app.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 180
  default_instance_warmup   = 180

  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 100
      max_healthy_percentage = 150
      auto_rollback          = true
    }
  }

  dynamic "tag" {
    for_each = {
      Name        = "${local.name}-web"
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    # Scaling policy owns the live size after the first deployment.
    ignore_changes = [desired_capacity]
  }

  depends_on = [aws_lb_listener.https, aws_vpc_security_group_ingress_rule.from_alb, aws_vpc_security_group_egress_rule.to_app]
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "${local.name}-target-cpu"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60
  }
}
