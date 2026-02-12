### Project Configuration ###

variable "project" {
  description = "Name of the project"
  type        = string
  default     = "demo_pg_transport"
}

### Source DB Passwords ###

variable "frankfurt_source_db_password" {
  description = "Password for source database - located in Frankfurt"
  type        = string
  sensitive   = true
}

variable "ireland_source_db_password" {
  description = "Password for source database - located in Ireland"
  type        = string
  sensitive   = true
}

### Target DB Passwords ###

variable "frankfurt_target_db_password" {
  description = "Password for target database - located in Frankfurt"
  type        = string
  sensitive   = true
}
