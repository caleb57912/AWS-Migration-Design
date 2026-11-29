output "portal_url" {
  value = module.edge.portal_url
}

output "alb_dns_name" {
  description = "Internal only: resolves to private addresses"
  value       = module.compute.alb_dns_name
}

output "asg_name" {
  value = module.compute.asg_name
}

output "db_cluster_id" {
  value = module.database.cluster_id
}

output "db_writer_endpoint" {
  value = module.database.writer_endpoint
}

output "docs_bucket" {
  value = module.storage.bucket
}

output "vpc_id" {
  value = module.network.vpc_id
}
