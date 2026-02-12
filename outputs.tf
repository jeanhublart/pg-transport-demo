##########
### Common
##########

output "db_username" {
  value = aws_db_instance.source_frankfurt.username
}

output "db_port" {
  value = aws_db_instance.source_frankfurt.port
}

#############
### Frankfurt
#############

### Source DB Outputs
output "frankfurt_source_db_instance_identifier" {
  value = aws_db_instance.source_frankfurt.identifier
}

output "frankfurt_source_db_name" {
  value = aws_db_instance.source_frankfurt.db_name
}

output "frankfurt_source_db_endpoint" {
  value = aws_db_instance.source_frankfurt.address
}

output "frankfurt_source_db_parameter_group_name" {
  value = aws_db_instance.source_frankfurt.parameter_group_name
}

### Target DB Outputs
output "frankfurt_target_db_instance_identifier" {
  value = aws_db_instance.target_frankfurt.identifier
}

output "frankfurt_target_db_name" {
  value = aws_db_instance.target_frankfurt.db_name
}

output "frankfurt_target_db_endpoint" {
  value = aws_db_instance.target_frankfurt.address
}

output "frankfurt_target_db_parameter_group_name" {
  value = aws_db_instance.target_frankfurt.parameter_group_name
}

###########
### Ireland
###########

output "ireland_source_db_instance_identifier" {
  value = aws_db_instance.source_ireland.identifier
}

output "ireland_source_db_name" {
  value = aws_db_instance.source_ireland.db_name
}

output "ireland_source_db_endpoint" {
  value = aws_db_instance.source_ireland.address
}

output "ireland_source_db_parameter_group_name" {
  value = aws_db_instance.source_ireland.parameter_group_name
}
