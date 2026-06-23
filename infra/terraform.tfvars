aws_region = "us-east-1"

scripts_bucket_base_name      = "glue-scripts"
input_bucket_base_name        = "pipeline-input"
intermediate_bucket_base_name = "pipeline-intermediate"
output_bucket_base_name       = "pipeline-output"

glue_role_base_name       = "glue-pipeline-role"
glue_rds_sg_base_name     = "glue-rds-sg"
rds_subnet_group_base_name = "rds-subnet-group"
rds_parameter_group_base_name = "rds-parameter-group"
rds_identifier_base_name  = "pipeline-postgres"

rds_db_name        = "pipeline_db"
rds_username       = "pipelineadmin"
rds_engine_version = "15.7"
rds_instance_class = "db.t3.micro"

glue_job1_base_name = "source-to-intermediate"
glue_job2_base_name = "intermediate-to-refined"
glue_job3_base_name = "refined-to-rds"

rds_master_password = "K8m4qz7n2v6b1x9p"
