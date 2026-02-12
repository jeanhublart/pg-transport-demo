#############
### Frankfurt
#############

resource "aws_db_instance" "target_frankfurt" {
  db_name           = "frankfurttargetdb"
  identifier        = "frankfurttargetdb"
  engine            = "postgres"
  engine_version    = "16.11"
  instance_class    = "db.t4g.medium"
  storage_type      = "gp3"
  allocated_storage = 20
  username          = "john"
  password          = var.frankfurt_target_db_password

  parameter_group_name = aws_db_parameter_group.target_frankfurt.name
  db_subnet_group_name = aws_db_subnet_group.frankfurt.name
  apply_immediately    = false

  skip_final_snapshot = true
  publicly_accessible = true
  deletion_protection = false

  vpc_security_group_ids = [aws_security_group.public_access_frankfurt.id]
}

resource "aws_db_parameter_group" "target_frankfurt" {
  name        = "${replace(var.project, "_", "-")}-target-frankfurt"
  description = "Parameter group for target db"
  family      = "postgres16"

  parameter {
    name         = "shared_preload_libraries"
    value        = "pg_transport"
    apply_method = "pending-reboot"
  }
}
