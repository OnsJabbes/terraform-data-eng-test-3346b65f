variable "aws_region" {
  type = string
}

variable "scripts_bucket_base_name" {
  type = string
}

variable "input_bucket_base_name" {
  type = string
}

variable "intermediate_bucket_base_name" {
  type = string
}

variable "output_bucket_base_name" {
  type = string
}

variable "glue_role_base_name" {
  type = string
}

variable "glue_rds_sg_base_name" {
  type = string
}

variable "rds_subnet_group_base_name" {
  type = string
}

variable "rds_parameter_group_base_name" {
  type = string
}

variable "rds_identifier_base_name" {
  type = string
}

variable "rds_engine_version" {
  type = string
  default = "15.7"
}

variable "rds_instance_class" {
  type = string
  default = "db.t3.micro"
}

variable "rds_db_name" {
  type = string
}

variable "rds_username" {
  type = string
}

variable "glue_job1_base_name" {
  type = string
}

variable "glue_job2_base_name" {
  type = string
}

variable "glue_job3_base_name" {
  type = string
}

variable "rds_master_password" {
  type      = string
  sensitive = true
}
