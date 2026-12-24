output "writer_endpoint" {
  value = aws_rds_cluster.database.endpoint
}

output "master_secret_arn" {
  value = aws_rds_cluster.database.master_user_secret[0].secret_arn
}
