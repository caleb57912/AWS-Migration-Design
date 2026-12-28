mock_provider "aws" {}

variables {
  name       = "test"
  cidr_block = "10.10.0.0/16"
  azs        = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

run "each_tier_gets_its_own_blocks" {
  command = plan

  assert {
    condition     = tolist(aws_subnet.app[*].cidr_block) == tolist(["10.10.0.0/20", "10.10.16.0/20", "10.10.32.0/20"])
    error_message = "App subnets must use blocks 0 to 2."
  }

  assert {
    condition     = tolist(aws_subnet.integration[*].cidr_block) == tolist(["10.10.48.0/20", "10.10.64.0/20", "10.10.80.0/20"])
    error_message = "Integration subnets must use blocks 3 to 5."
  }

  assert {
    condition     = tolist(aws_subnet.data[*].cidr_block) == tolist(["10.10.96.0/20", "10.10.112.0/20", "10.10.128.0/20"])
    error_message = "Data subnets must use blocks 6 to 8."
  }
}

run "only_app_and_integration_reach_the_database" {
  command = plan

  assert {
    condition     = toset([for rule in aws_network_acl.data.ingress : rule.cidr_block]) == toset(concat(aws_subnet.app[*].cidr_block, aws_subnet.integration[*].cidr_block))
    error_message = "The data tier must accept traffic only from the app and integration subnets."
  }

  assert {
    condition     = alltrue([for rule in aws_network_acl.data.ingress : rule.from_port == 5432 && rule.to_port == 5432])
    error_message = "The data tier must accept only PostgreSQL."
  }
}

run "no_internet_gateway_by_default" {
  command = plan

  assert {
    condition     = length(aws_internet_gateway.this) == 0
    error_message = "The internet gateway must be opt-in."
  }
}

run "two_zones_are_refused" {
  command = plan

  variables {
    azs = ["us-west-2a", "us-west-2b"]
  }

  expect_failures = [var.azs]
}
