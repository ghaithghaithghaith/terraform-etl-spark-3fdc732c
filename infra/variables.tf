variable "aws_region" {
  type        = string
  description = "AWS region for deployment."
}

variable "environment" {
  type        = string
  description = "Environment name used for tagging."
}

variable "scripts_bucket_base_name" {
  type        = string
  description = "Base name for the Glue scripts S3 bucket."
}

variable "data_bucket_base_name" {
  type        = string
  description = "Base name for the landing/temp/output S3 bucket."
}

variable "glue_job_base_name" {
  type        = string
  description = "Base name for the Glue job."
}

variable "glue_role_base_name" {
  type        = string
  description = "Base name for the Glue IAM role."
}

variable "glue_role_policy_base_name" {
  type        = string
  description = "Base name for the Glue IAM role policy."
}

variable "glue_script_key" {
  type        = string
  description = "S3 object key for the Glue test script."
  default     = "glue_test_script.py"
}

variable "landing_prefix" {
  type        = string
  description = "S3 prefix for landing data."
  default     = "landing"
}

variable "temp_prefix" {
  type        = string
  description = "S3 prefix for temporary Glue working data."
  default     = "temp"
}

variable "output_prefix" {
  type        = string
  description = "S3 prefix for processed output data."
  default     = "output"
}

variable "glue_version" {
  type        = string
  description = "AWS Glue version."
  default     = "5.0"
}

variable "worker_type" {
  type        = string
  description = "Glue worker type."
  default     = "G.1X"
}

variable "number_of_workers" {
  type        = number
  description = "Number of Glue workers."
  default     = 2
}

variable "timeout_minutes" {
  type        = number
  description = "Glue job timeout in minutes."
  default     = 2880
}

variable "max_retries" {
  type        = number
  description = "Maximum Glue job retries."
  default     = 0
}

variable "execution_class" {
  type        = string
  description = "Glue execution class."
  default     = "STANDARD"
}
