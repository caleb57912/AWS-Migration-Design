variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "alb_arn" {
  type = string
}

variable "alb_dns_name" {
  type = string
}

variable "alb_sg_id" {
  description = "Load balancer security group that CloudFront must be allowed into"
  type        = string
}

variable "vpc_id" {
  type = string
}
