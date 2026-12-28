mock_provider "aws" {}

variables {
  name       = "test"
  vpc_id     = "vpc-00000000000000000"
  vpc_cidr   = "10.10.0.0/16"
  subnet_ids = ["subnet-00000000000000001", "subnet-00000000000000002", "subnet-00000000000000003"]
}

run "instances_are_hardened" {
  command = plan

  assert {
    condition     = aws_launch_template.app.metadata_options[0].http_tokens == "required"
    error_message = "Instances must require IMDSv2."
  }

  assert {
    condition     = aws_ebs_encryption_by_default.this.enabled && tobool(aws_launch_template.app.block_device_mappings[0].ebs[0].encrypted)
    error_message = "Volumes must be encrypted."
  }
}

run "load_balancer_stays_private" {
  command = plan

  assert {
    condition     = aws_lb.this.internal
    error_message = "The load balancer must be internal."
  }
}

run "one_instance_per_zone_at_minimum" {
  command = plan

  assert {
    condition     = aws_autoscaling_group.app.min_size >= length(var.subnet_ids)
    error_message = "The group must never drop below one instance per zone."
  }
}
