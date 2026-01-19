terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region     = var.region
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
}

resource "random_id" "bucket_suffix" {
  byte_length = 8
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "velero-dr-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["${var.region}a", "${var.region}b", "${var.region}c"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Environment = "dev"
    Project     = "velero-dr"
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = "1.29"

  cluster_endpoint_public_access = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    default = {
      min_size     = 2
      max_size     = 3
      desired_size = 2

      instance_types = ["t3.micro"]
      capacity_type  = "ON_DEMAND"
    }
  }

  tags = {
    Environment = "dev"
    Project     = "velero-dr"
  }
}



resource "local_file" "kubeconfig" {
  depends_on = [module.eks]
  filename   = "${path.module}/kubeconfig"
  content = templatefile("${path.module}/kubeconfig.tpl", {
    cluster_name        = module.eks.cluster_name
    endpoint            = module.eks.cluster_endpoint
    cluster_auth_base64 = module.eks.cluster_certificate_authority_data
    region              = var.region
  })
}

resource "aws_s3_bucket" "velero_bucket" {
  bucket = "velero-dr-demo-bucket-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "Velero Backup Bucket"
    Environment = "dev"
  }
}

resource "aws_s3_bucket_versioning" "velero_bucket_versioning" {
  bucket = aws_s3_bucket.velero_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_resourcegroups_group" "velero_dr" {
  name = "velero-dr-resources"

  resource_query {
    query = <<JSON
{
  "ResourceTypeFilters": ["AWS::AllSupported"],
  "TagFilters": [
    {
      "Key": "Project",
      "Values": ["velero-dr"]
    }
  ]
}
JSON
  }
}
