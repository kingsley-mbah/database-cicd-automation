variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "cluster_name" {
  type = string
}

variable "engine_version" {
  type        = string
  description = "Approved Aurora PostgreSQL engine version available in the target region."
}

variable "subnet_group_name" {
  type        = string
  description = "Existing approved private DB subnet group in at least two AZs."
}

variable "security_group_ids" {
  type        = set(string)
  description = "Existing approved DB security groups with narrowly scoped PostgreSQL access."
  validation {
    condition     = length(var.security_group_ids) > 0
    error_message = "Provide at least one approved database security group."
  }
}

variable "final_snapshot_identifier" {
  type        = string
  description = "Unique final snapshot identifier; verify no existing snapshot uses it."
}

variable "instance_class" {
  type    = string
  default = "db.r6g.large"
}

variable "deletion_protection" {
  type    = bool
  default = true
}

variable "environment" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "qa", "staging", "prod"], var.environment)
    error_message = "Use dev, qa, staging or prod."
  }
}
