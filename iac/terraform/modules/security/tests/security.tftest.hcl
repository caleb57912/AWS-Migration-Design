mock_provider "aws" {}

variables {
  name = "test"
}

run "logging_and_keys_are_hardened" {
  command = plan

  assert {
    condition     = aws_kms_key.this.enable_key_rotation
    error_message = "The data key must rotate."
  }

  assert {
    condition     = aws_cloudtrail.this.is_multi_region_trail && aws_cloudtrail.this.enable_log_file_validation
    error_message = "CloudTrail must cover every region and validate its log files."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.logs.block_public_policy && aws_s3_bucket_public_access_block.logs.restrict_public_buckets
    error_message = "The log bucket must block public access."
  }
}

run "guardduty_is_off_by_default" {
  command = plan

  assert {
    condition     = length(aws_guardduty_detector.this) == 0
    error_message = "GuardDuty must not start until it is asked for."
  }
}

run "guardduty_can_be_enabled" {
  command = plan

  variables {
    enable_guardduty = true
  }

  assert {
    condition     = length(aws_guardduty_detector.this) == 1
    error_message = "enable_guardduty must create one detector."
  }
}
