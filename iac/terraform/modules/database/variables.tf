variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Data-tier subnets"
  type        = list(string)
}

variable "azs" {
  description = "AZs for the writer and the reader, in that order"
  type        = list(string)
}

variable "app_sg_id" {
  description = "Security group allowed to connect on 5432"
  type        = string
}

variable "kms_key_arn" {
  type = string
}

variable "instance_class" {
  description = "Smallest Aurora class for the slice; the design uses db.r7g.large"
  type        = string
  default     = "db.t4g.medium"
}
