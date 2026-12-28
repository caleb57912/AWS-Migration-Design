mock_provider "aws" {}

variables {
  name        = "test"
  vpc_id      = "vpc-00000000000000000"
  subnet_ids  = ["subnet-00000000000000001", "subnet-00000000000000002", "subnet-00000000000000003"]
  azs         = ["us-west-2a", "us-west-2b"]
  app_sg_id   = "sg-00000000000000000"
  kms_key_arn = "arn:aws:kms:us-west-2:111122223333:key/00000000-0000-0000-0000-000000000000"
}

run "data_is_encrypted_and_private" {
  command = plan

  assert {
    condition     = aws_rds_cluster.this.storage_encrypted && aws_rds_cluster.this.kms_key_id == var.kms_key_arn
    error_message = "The cluster must be encrypted with the environment's key."
  }

  assert {
    condition     = aws_rds_cluster.this.manage_master_user_password
    error_message = "The master password must be managed by AWS, never set in code."
  }

  assert {
    condition     = anytrue([for item in aws_rds_cluster_parameter_group.this.parameter : item.name == "rds.force_ssl" && item.value == "1"])
    error_message = "Connections must require TLS."
  }

  assert {
    condition     = alltrue([for instance in aws_rds_cluster_instance.this : instance.publicly_accessible == false])
    error_message = "Database instances must not be public."
  }
}

run "only_the_app_tier_can_connect" {
  command = plan

  assert {
    condition     = aws_vpc_security_group_ingress_rule.db_from_app.referenced_security_group_id == var.app_sg_id && aws_vpc_security_group_ingress_rule.db_from_app.from_port == 5432
    error_message = "Only the app security group may connect, on PostgreSQL."
  }
}

run "writer_and_reader_are_in_different_zones" {
  command = plan

  assert {
    condition     = length(distinct(aws_rds_cluster_instance.this[*].availability_zone)) == 2
    error_message = "The failover target must be in another zone."
  }
}
