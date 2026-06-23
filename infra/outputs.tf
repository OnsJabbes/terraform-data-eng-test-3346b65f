output "scripts_bucket_name" {
  value = aws_s3_bucket.scripts.bucket
}

output "input_bucket_name" {
  value = aws_s3_bucket.input.bucket
}

output "intermediate_bucket_name" {
  value = aws_s3_bucket.intermediate.bucket
}

output "output_bucket_name" {
  value = aws_s3_bucket.output.bucket
}

output "glue_job1_name" {
  value = aws_glue_job.job1.name
}

output "glue_job2_name" {
  value = aws_glue_job.job2.name
}

output "glue_job3_name" {
  value = aws_glue_job.job3.name
}

output "glue_job1_arn" {
  value = aws_glue_job.job1.arn
}

output "glue_job2_arn" {
  value = aws_glue_job.job2.arn
}

output "glue_job3_arn" {
  value = aws_glue_job.job3.arn
}

output "glue_test_script_s3_uri_job1" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job1_script.key}"
}

output "glue_test_script_s3_uri_job2" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job2_script.key}"
}

output "glue_test_script_s3_uri_job3" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job3_script.key}"
}

output "rds_address" {
  value = aws_db_instance.postgres.address
}

output "rds_db_name" {
  value = aws_db_instance.postgres.db_name
}

output "rds_username" {
  value = aws_db_instance.postgres.username
}

output "rds_password" {
  value     = var.rds_master_password
  sensitive = true
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "rds_port" {
  value = aws_db_instance.postgres.port
}

output "rds_arn" {
  value = aws_db_instance.postgres.arn
}

output "rds_instance_id" {
  value = aws_db_instance.postgres.id
}
