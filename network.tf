################
## VPC Frankfurt
################

resource "aws_vpc" "frankfurt" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project}-frankfurt"
  }
}

resource "aws_internet_gateway" "frankfurt" {
  vpc_id = aws_vpc.frankfurt.id

  tags = {
    Name = "${var.project}-frankfurt-igw"
  }
}

### Public subnets a & b
resource "aws_subnet" "frankfurt_public_a" {
  vpc_id                  = aws_vpc.frankfurt.id
  cidr_block              = "10.1.1.0/24"
  availability_zone       = "eu-central-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project}-frankfurt-public-subnet-a"
  }
}

resource "aws_subnet" "frankfurt_public_b" {
  vpc_id                  = aws_vpc.frankfurt.id
  cidr_block              = "10.1.2.0/24"
  availability_zone       = "eu-central-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project}-frankfurt-public-subnet-b"
  }
}

resource "aws_route_table" "frankfurt_public" {
  vpc_id = aws_vpc.frankfurt.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.frankfurt.id
  }

  tags = {
    Name = "${var.project}-frankfurt-public-rt"
  }
}

resource "aws_route_table_association" "frankfurt_public_a" {
  subnet_id      = aws_subnet.frankfurt_public_a.id
  route_table_id = aws_route_table.frankfurt_public.id
}

resource "aws_route_table_association" "frankfurt_public_b" {
  subnet_id      = aws_subnet.frankfurt_public_b.id
  route_table_id = aws_route_table.frankfurt_public.id
}

### DB Subnet Group for RDS
resource "aws_db_subnet_group" "frankfurt" {
  name       = "${replace(var.project, "_", "-")}-frankfurt-db-subnet"
  subnet_ids = [aws_subnet.frankfurt_public_a.id, aws_subnet.frankfurt_public_b.id]

  tags = {
    Name = "${var.project}-frankfurt-db-subnet-group"
  }
}

##############
## VPC Ireland
##############

resource "aws_vpc" "ireland" {
  provider = aws.ireland

  cidr_block           = "10.1.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project}-ireland"
  }
}

resource "aws_internet_gateway" "ireland" {
  provider = aws.ireland

  vpc_id = aws_vpc.ireland.id

  tags = {
    Name = "${var.project}-ireland-igw"
  }
}

### Public subnets a & b
resource "aws_subnet" "ireland_public_a" {
  provider = aws.ireland

  vpc_id                  = aws_vpc.ireland.id
  cidr_block              = "10.1.1.0/24"
  availability_zone       = "eu-west-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project}-ireland-public-subnet-a"
  }
}

resource "aws_subnet" "ireland_public_b" {
  provider = aws.ireland

  vpc_id                  = aws_vpc.ireland.id
  cidr_block              = "10.1.2.0/24"
  availability_zone       = "eu-west-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project}-ireland-public-subnet-b"
  }
}

resource "aws_route_table" "ireland_public" {
  provider = aws.ireland

  vpc_id = aws_vpc.ireland.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ireland.id
  }

  tags = {
    Name = "${var.project}-ireland-public-rt"
  }
}

resource "aws_route_table_association" "ireland_public_a" {
  provider = aws.ireland

  subnet_id      = aws_subnet.ireland_public_a.id
  route_table_id = aws_route_table.ireland_public.id
}

resource "aws_route_table_association" "ireland_public_b" {
  provider = aws.ireland

  subnet_id      = aws_subnet.ireland_public_b.id
  route_table_id = aws_route_table.ireland_public.id
}

### DB Subnet Group for RDS
resource "aws_db_subnet_group" "ireland" {
  provider = aws.ireland

  name       = "${replace(var.project, "_", "-")}-ireland-db-subnet"
  subnet_ids = [aws_subnet.ireland_public_a.id, aws_subnet.ireland_public_b.id]

  tags = {
    Name = "${var.project}-ireland-db-subnet-group"
  }
}
