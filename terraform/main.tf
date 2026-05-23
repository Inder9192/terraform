terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    ec2 = var.localstack_endpoint
    s3  = var.localstack_endpoint
    iam = var.localstack_endpoint
  }
}

locals {
  common_tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = "terraform"
  }
}


# Network module

module "network" {
  source = "./modules/network"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  availability_zones  = var.availability_zones
  ssh_ingress_cidr    = var.ssh_ingress_cidr
  project             = var.project
  environment         = var.environment
  owner               = var.owner
}


# EC2 web tier

resource "aws_instance" "web" {
  count         = 2
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = module.network.public_subnet_ids[count.index]

  vpc_security_group_ids = [module.network.web_security_group_id]

  tags = merge(local.common_tags, {
    Name = "${var.project}-${var.environment}-web-${count.index + 1}"
    Tier = "web"
  })
}


# S3 log bucket

resource "aws_s3_bucket" "logs" {
  bucket        = "${lower(var.project)}-${var.environment}-app-logs"
  force_destroy = true

  lifecycle_rule {
    id      = "expire-noncurrent-versions"
    enabled = true

    noncurrent_version_expiration {
      days = 30
    }
  }

  tags = merge(local.common_tags, {
    Name    = "${var.project}-${var.environment}-app-logs"
    Purpose = "application-logs"
  })
}

resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket = aws_s3_bucket.logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# Orphaned EBS volume (intentional test fixture for janitor)

resource "aws_ebs_volume" "orphan_test" {
  availability_zone = var.availability_zones[0]
  size              = 10
  type              = "gp3"

  tags = merge(local.common_tags, {
    Name    = "${var.project}-${var.environment}-orphan-test"
    Purpose = "janitor-test-fixture"
  })
}