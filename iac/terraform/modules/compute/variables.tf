variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  description = "VPC address range, used for the app tier's database rule"
  type        = string
}

variable "subnet_ids" {
  description = "App-tier subnets, one per AZ"
  type        = list(string)
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
