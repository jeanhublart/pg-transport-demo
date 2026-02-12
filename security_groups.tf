#################
### Public access
#################

### Frankfurt
resource "aws_security_group" "public_access_frankfurt" {
  name                   = "${replace(var.project, "_", "-")}-public-access-frankfurt"
  description            = "Security group to allow public access to databases (Frankfurt) - project ${var.project}"
  vpc_id                 = aws_vpc.frankfurt.id
  revoke_rules_on_delete = true
}

resource "aws_vpc_security_group_ingress_rule" "allow_public_access_postgres_frankfurt" {
  security_group_id = aws_security_group.public_access_frankfurt.id

  cidr_ipv4 = "0.0.0.0/0"

  from_port   = "5432"
  to_port     = "5432"
  ip_protocol = "tcp"
  description = "Allow source db (Frankfurt) public access"
}

resource "aws_vpc_security_group_egress_rule" "allow_public_access_postgres_frankfurt" {
  security_group_id = aws_security_group.public_access_frankfurt.id

  cidr_ipv4 = "0.0.0.0/0"

  from_port   = "5432"
  to_port     = "5432"
  ip_protocol = "tcp"
  description = "Allow source db (Frankfurt) public access"
}

### Ireland
resource "aws_security_group" "public_access_ireland" {
  provider = aws.ireland

  name                   = "${replace(var.project, "_", "-")}-public-access-ireland"
  description            = "Security group to allow public access to databases (Ireland) - project ${var.project}"
  vpc_id                 = aws_vpc.ireland.id
  revoke_rules_on_delete = true
}

resource "aws_vpc_security_group_ingress_rule" "allow_public_access_postgres_ireland" {
  provider = aws.ireland

  security_group_id = aws_security_group.public_access_ireland.id

  cidr_ipv4 = "0.0.0.0/0"

  from_port   = "5432"
  to_port     = "5432"
  ip_protocol = "tcp"
  description = "Allow source db (Ireland) public access"
}

resource "aws_vpc_security_group_egress_rule" "allow_public_access_postgres_ireland" {
  provider = aws.ireland

  security_group_id = aws_security_group.public_access_ireland.id

  cidr_ipv4 = "0.0.0.0/0"

  from_port   = "5432"
  to_port     = "5432"
  ip_protocol = "tcp"
  description = "Allow source db (Ireland) public access"
}
