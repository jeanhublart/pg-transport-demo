#############
### Frankfurt
#############

resource "aws_db_instance" "source_frankfurt" {
  db_name           = "frankfurtsourcedb"
  identifier        = "frankfurtsourcedb"
  engine            = "postgres"
  engine_version    = "16.8"
  instance_class    = "db.t4g.medium"
  storage_type      = "gp2"
  allocated_storage = 30
  username          = "john"
  password          = var.frankfurt_source_db_password

  parameter_group_name = aws_db_parameter_group.source_frankfurt.name
  db_subnet_group_name = aws_db_subnet_group.frankfurt.name
  apply_immediately    = false

  skip_final_snapshot = true
  publicly_accessible = true
  deletion_protection = false

  vpc_security_group_ids = [aws_security_group.public_access_frankfurt.id]
}

resource "aws_db_parameter_group" "source_frankfurt" {
  name        = "${replace(var.project, "_", "-")}-source-frankfurt"
  description = "Parameter group for source db"
  family      = "postgres16"

  parameter {
    name         = "shared_preload_libraries"
    value        = "pg_transport"
    apply_method = "pending-reboot"
  }
}

###########
### Ireland
###########

resource "aws_db_instance" "source_ireland" {
  provider = aws.ireland

  db_name           = "irelandsourcedb"
  identifier        = "irelandsourcedb"
  engine            = "postgres"
  engine_version    = "16.8"
  instance_class    = "db.t4g.medium"
  storage_type      = "gp3"
  allocated_storage = 20
  username          = "john"
  password          = var.ireland_source_db_password

  parameter_group_name = aws_db_parameter_group.source_ireland.name
  db_subnet_group_name = aws_db_subnet_group.ireland.name
  apply_immediately    = false

  skip_final_snapshot = true
  publicly_accessible = true
  deletion_protection = false

  vpc_security_group_ids = [aws_security_group.public_access_ireland.id]
}

resource "aws_db_parameter_group" "source_ireland" {
  provider = aws.ireland

  name        = "${replace(var.project, "_", "-")}-source-ireland"
  description = "Parameter group for source db"
  family      = "postgres16"

  parameter {
    name         = "shared_preload_libraries"
    value        = "pg_transport"
    apply_method = "pending-reboot"
  }
}
