variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key every object must be encrypted with"
  type        = string
}
