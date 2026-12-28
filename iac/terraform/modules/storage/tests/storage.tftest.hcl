mock_provider "aws" {}

variables {
  name        = "test"
  kms_key_arn = "arn:aws:kms:us-west-2:111122223333:key/00000000-0000-0000-0000-000000000000"
}

run "documents_are_locked_down" {
  command = plan

  assert {
    condition     = aws_s3_bucket.docs.object_lock_enabled
    error_message = "Object Lock can only be set when the bucket is created."
  }

  assert {
    condition     = aws_s3_bucket_versioning.docs.versioning_configuration[0].status == "Enabled"
    error_message = "The document bucket must keep versions."
  }

  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.docs.block_public_acls,
      aws_s3_bucket_public_access_block.docs.block_public_policy,
      aws_s3_bucket_public_access_block.docs.ignore_public_acls,
      aws_s3_bucket_public_access_block.docs.restrict_public_buckets,
    ])
    error_message = "All four public access blocks must be on."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.docs.rule).apply_server_side_encryption_by_default).kms_master_key_id == var.kms_key_arn
    error_message = "Documents must be encrypted with the environment's key."
  }
}
