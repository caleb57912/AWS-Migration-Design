locals {
  tags = {
    Environment  = "slice"
    Owner        = "it-infra"
    CostCenter   = "shared"
    Application  = "ehr"
    DataClass    = "internal"
    Compliance   = "none"
    BackupPolicy = "none"
    ManagedBy    = "terraform"
  }
}

provider "aws" {
  region = "us-west-2"
  default_tags {
    tags = local.tags
  }
}

# Second copy of the provider pointed at us-east-1, for the CloudFront WAF
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
  default_tags {
    tags = local.tags
  }
}
