output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "log_bucket_name" {
  description = "Name of the S3 application-log bucket"
  value       = aws_s3_bucket.logs.id
}

output "web_instance_ids" {
  description = "EC2 instance IDs for web tier"
  value       = aws_instance.web[*].id
}

output "orphan_ebs_volume_id" {
  description = "ID of the intentionally-orphaned EBS volume"
  value       = aws_ebs_volume.orphan_test.id
}