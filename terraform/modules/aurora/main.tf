resource "aws_rds_cluster" "database" {
  cluster_identifier              = var.cluster_name
  engine                          = "aurora-postgresql"
  engine_version                  = var.engine_version
  database_name                   = "cicd_lab"
  master_username                 = "dbadmin"
  manage_master_user_password     = true
  db_subnet_group_name            = var.subnet_group_name
  vpc_security_group_ids          = var.security_group_ids
  storage_encrypted               = true
  backup_retention_period         = 7
  deletion_protection             = var.deletion_protection
  skip_final_snapshot             = false
  final_snapshot_identifier       = var.final_snapshot_identifier
  copy_tags_to_snapshot           = true
  enabled_cloudwatch_logs_exports = ["postgresql"]
  apply_immediately               = false

  tags = {
    Project     = "database-cicd-automation"
    Environment = var.environment
  }
}

resource "aws_rds_cluster_instance" "writer_candidate" {
  identifier           = "${var.cluster_name}-1"
  cluster_identifier   = aws_rds_cluster.database.id
  instance_class       = var.instance_class
  engine               = aws_rds_cluster.database.engine
  engine_version       = aws_rds_cluster.database.engine_version
  db_subnet_group_name = var.subnet_group_name
  publicly_accessible  = false
  apply_immediately    = false
}
