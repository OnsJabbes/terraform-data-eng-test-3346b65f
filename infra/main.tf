
# ─────────────────────────────────────────────────────────────────────────────
# Remote backend — state stored in S3, locking via DynamoDB
# (Provisioned by the bootstrap/ folder)
# ─────────────────────────────────────────────────────────────────────────────
terraform {
  backend "s3" {
    bucket         = "tfstate-data-eng-test-tebh06r4"
    key            = "infra/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tflock-data-eng-test-tebh06r4"
    encrypt        = true
  }
}

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.5"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_region" "current" {}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_iam_policy_document" "glue_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

resource "random_string" "suffix" {
  length  = 17
  upper   = false
  special = false
}

resource "aws_s3_bucket" "scripts" {
  bucket        = "${var.scripts_bucket_base_name}-${random_string.suffix.result}"
  force_destroy = true
}

resource "aws_s3_bucket" "input" {
  bucket        = "${var.input_bucket_base_name}-${random_string.suffix.result}"
  force_destroy = true
}

resource "aws_s3_bucket" "intermediate" {
  bucket        = "${var.intermediate_bucket_base_name}-${random_string.suffix.result}"
  force_destroy = true
}

resource "aws_s3_bucket" "output" {
  bucket        = "${var.output_bucket_base_name}-${random_string.suffix.result}"
  force_destroy = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "scripts" {
  bucket = aws_s3_bucket.scripts.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "input" {
  bucket = aws_s3_bucket.input.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "intermediate" {
  bucket = aws_s3_bucket.intermediate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "output" {
  bucket = aws_s3_bucket.output.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "glue_job1_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/job1_source_to_intermediate.py"
  content_type = "text/x-python"
  content      = <<-EOF
import sys
print("TEST Glue job 1 script")
EOF
}

resource "aws_s3_object" "glue_job2_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/job2_intermediate_to_refined.py"
  content_type = "text/x-python"
  content      = <<-EOF
import sys
print("TEST Glue job 2 script")
EOF
}

resource "aws_s3_object" "glue_job3_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/job3_refined_to_rds.py"
  content_type = "text/x-python"
  content      = <<-EOF
import sys
print("TEST Glue job 3 script")
EOF
}

resource "aws_iam_role" "glue" {
  name               = "${var.glue_role_base_name}-${random_string.suffix.result}"
  assume_role_policy = data.aws_iam_policy_document.glue_assume_role.json
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy_attachment" "glue_admin" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_security_group" "glue_rds" {
  name        = "${var.glue_rds_sg_base_name}-${random_string.suffix.result}"
  description = "Open access for Glue and RDS testing"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 0
    to_port   = 65535
    protocol  = "tcp"
    self      = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_subnet_group" "rds" {
  name       = "${var.rds_subnet_group_base_name}-${random_string.suffix.result}"
  subnet_ids = slice(data.aws_subnets.default.ids, 0, 2)
}

resource "aws_db_parameter_group" "rds" {
  name   = "${var.rds_parameter_group_base_name}-${random_string.suffix.result}"
  family = "postgres15"

  parameter {
    name         = "rds.force_ssl"
    value        = "0"
    apply_method = "immediate"
  }
}

resource "aws_db_instance" "postgres" {
  identifier                          = "${var.rds_identifier_base_name}-${random_string.suffix.result}"
  allocated_storage                   = 20
  engine                              = "postgres"
  engine_version                      = var.rds_engine_version
  instance_class                      = var.rds_instance_class
  db_name                             = var.rds_db_name
  username                            = var.rds_username
  manage_master_user_password         = true
  publicly_accessible                 = true
  storage_encrypted                   = true
  backup_retention_period             = 7
  skip_final_snapshot                 = true
  deletion_protection                 = false
  db_subnet_group_name                = aws_db_subnet_group.rds.name
  vpc_security_group_ids              = [aws_security_group.glue_rds.id]
  parameter_group_name                = aws_db_parameter_group.rds.name
  apply_immediately                   = true
  auto_minor_version_upgrade          = true
  multi_az                            = false
  network_type                        = "IPV4"
  iam_database_authentication_enabled = true
}

resource "aws_glue_job" "job1" {
  name         = "${var.glue_job1_base_name}-${random_string.suffix.result}"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "3.0"
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 60

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job1_script.key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--enable-continuous-cloudwatch-log" = "true"
    "--input_bucket"                     = aws_s3_bucket.input.bucket
    "--output_bucket"                    = aws_s3_bucket.intermediate.bucket
  }

  lifecycle {
    ignore_changes = [tags_all]
  }

  depends_on = [
    aws_s3_object.glue_job1_script
  ]
}

resource "aws_glue_job" "job2" {
  name         = "${var.glue_job2_base_name}-${random_string.suffix.result}"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "3.0"
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 60

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job2_script.key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--enable-continuous-cloudwatch-log" = "true"
    "--input_bucket"                     = aws_s3_bucket.intermediate.bucket
    "--output_bucket"                    = aws_s3_bucket.output.bucket
  }

  lifecycle {
    ignore_changes = [tags_all]
  }

  depends_on = [
    aws_s3_object.glue_job2_script,
    aws_glue_job.job1
  ]
}

resource "aws_glue_job" "job3" {
  name         = "${var.glue_job3_base_name}-${random_string.suffix.result}"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "3.0"
  max_capacity = 0.0625
  max_retries  = 0
  timeout      = 60

  command {
    name            = "pythonshell"
    python_version  = "3.9"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job3_script.key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--enable-continuous-cloudwatch-log" = "true"
    "--input_bucket"                     = aws_s3_bucket.output.bucket
    "--rds_host"                         = aws_db_instance.postgres.address
    "--rds_db_name"                      = aws_db_instance.postgres.db_name
    "--rds_username"                     = aws_db_instance.postgres.username
  }

  lifecycle {
    ignore_changes = [tags_all]
  }

  depends_on = [
    aws_s3_object.glue_job3_script,
    aws_glue_job.job2
  ]
}
