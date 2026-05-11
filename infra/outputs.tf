output "scripts_bucket_name" {
  value = aws_s3_bucket.scripts.id
}

output "scripts_bucket_arn" {
  value = aws_s3_bucket.scripts.arn
}

output "data_bucket_name" {
  value = aws_s3_bucket.data.id
}

output "data_bucket_arn" {
  value = aws_s3_bucket.data.arn
}

output "glue_script_object_arn" {
  value = aws_s3_object.glue_test_script.arn
}

output "glue_script_object_version_id" {
  value = aws_s3_object.glue_test_script.version_id
}

output "glue_job_name" {
  value = aws_glue_job.etl.id
}

output "glue_job_arn" {
  value = aws_glue_job.etl.arn
}

output "glue_role_arn" {
  value = aws_iam_role.glue_job.arn
}

output "glue_role_name" {
  value = aws_iam_role.glue_job.name
}

output "landing_s3_uri" {
  value = "s3://${aws_s3_bucket.data.bucket}/${var.landing_prefix}/"
}

output "temp_s3_uri" {
  value = "s3://${aws_s3_bucket.data.bucket}/${var.temp_prefix}/"
}

output "output_s3_uri" {
  value = "s3://${aws_s3_bucket.data.bucket}/${var.output_prefix}/"
}

output "script_s3_uri" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/scripts/${var.glue_script_key}"
}
