resource "aws_vpc" "vpc1" {

  cidr_block = var.vpc_cidr

  tags = {
    Name = var.vpc_name
  }
}

resource "aws_subnet" "private_subnet" {

  vpc_id     = aws_vpc.vpc1.id
  cidr_block = var.private_subnet_cidr

  tags = {
    Name = var.private_subnet_name
  }
}

resource "aws_subnet" "public_subnet" {

  vpc_id     = aws_vpc.vpc1.id
  cidr_block = var.public_subnet_cidr

  map_public_ip_on_launch = true

  tags = {
    Name = var.public_subnet_name
  }
}

resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.vpc1.id
}

resource "aws_route_table" "public_rt" {

  vpc_id = aws_vpc.vpc1.id

  route {

    cidr_block = var.internet_cidr
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "pubassociation" {

  route_table_id = aws_route_table.public_rt.id
  subnet_id      = aws_subnet.public_subnet.id
}

resource "aws_route_table" "private_rt" {

  vpc_id = aws_vpc.vpc1.id
}

resource "aws_route_table_association" "private_association" {

  route_table_id = aws_route_table.private_rt.id
  subnet_id      = aws_subnet.private_subnet.id
}

resource "aws_security_group" "bastion" {

  vpc_id = aws_vpc.vpc1.id
  name   = var.bastion_security_group_name

  egress {

    from_port = 0
    to_port   = 0
    protocol  = "-1"

    cidr_blocks = [var.internet_cidr]
  }
}

resource "aws_security_group_rule" "bastion_ingress" {

  for_each = toset([for port in var.ports : tostring(port)])

  type = "ingress"

  from_port = tonumber(each.value)
  to_port   = tonumber(each.value)

  protocol = "tcp"

  cidr_blocks = [var.allowed_ingress_cidr]

  security_group_id = aws_security_group.bastion.id
}

resource "aws_security_group" "private_sg" {

  vpc_id = aws_vpc.vpc1.id
  name   = var.private_security_group_name

  ingress {

    from_port = var.ssh_port
    to_port   = var.ssh_port

    protocol = "tcp"

    security_groups = [
      aws_security_group.bastion.id
    ]
  }

  egress {

    from_port = 0
    to_port   = 0
    protocol  = "-1"

    cidr_blocks = [var.internet_cidr]
  }
}

resource "aws_instance" "bastion_host" {

  ami           = var.ami_id
  instance_type = var.bastion_instance_type

  subnet_id = aws_subnet.public_subnet.id

  vpc_security_group_ids = [
    aws_security_group.bastion.id
  ]

  associate_public_ip_address = true

  key_name = var.key_name

  tags = {
    Name = var.bastion_instance_name
  }
}

resource "aws_instance" "private_instance" {

  ami           = var.ami_id
  instance_type = var.private_instance_type

  subnet_id = aws_subnet.private_subnet.id

  vpc_security_group_ids = [
    aws_security_group.private_sg.id
  ]

  associate_public_ip_address = false

  key_name = var.key_name

  tags = {
    Name = var.private_instance_name
  }
}
