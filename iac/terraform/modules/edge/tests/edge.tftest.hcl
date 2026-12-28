mock_provider "aws" {}

mock_provider "aws" {
  alias = "us_east_1"
}

variables {
  name         = "test"
  alb_arn      = "arn:aws:elasticloadbalancing:us-west-2:111122223333:loadbalancer/app/test/0000000000000000"
  alb_dns_name = "internal-test.us-west-2.elb.amazonaws.com"
  alb_sg_id    = "sg-00000000000000000"
  vpc_id       = "vpc-00000000000000000"
}

run "traffic_is_filtered_and_encrypted" {
  command = plan

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  assert {
    condition     = aws_wafv2_web_acl.this.scope == "CLOUDFRONT"
    error_message = "The web ACL must be the CloudFront kind."
  }

  assert {
    condition     = toset([for rule in aws_wafv2_web_acl.this.rule : rule.name]) == toset(["common", "known-bad-inputs", "rate-limit"])
    error_message = "The web ACL must keep both managed rule groups and the rate limit."
  }

  assert {
    condition     = aws_cloudfront_distribution.this.default_cache_behavior[0].viewer_protocol_policy == "redirect-to-https"
    error_message = "Visitors must be moved to HTTPS."
  }
}
