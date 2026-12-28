# Bootstrap

Creates the S3 bucket for remote Terraform state and the monthly budget alerts ($10 and $20 by default).

[← Back to Terraform](../README.md)

It runs with local state once, because the remote state bucket can't store the state of its own creation. The bucket is versioned, encrypted, blocks public access, refuses non-TLS requests, and is protected from `terraform destroy`.

The `alert_email` variable is required. Put it in a `.tfvars` file, which Git ignores.
