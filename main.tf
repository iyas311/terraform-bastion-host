provider "aws" {

  region = "us-east-1"
}

resource "aws_vpc" "vpc1" {

  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "private_subnet" {

  vpc_id     = aws_vpc.vpc1.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_subnet" "public_subnet" {

  vpc_id     = aws_vpc.vpc1.id
  cidr_block = "10.0.2.0/24"

  map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.vpc1.id
}

resource "aws_route_table" "public_rt" {

  vpc_id = aws_vpc.vpc1.id

  route {

    cidr_block = "0.0.0.0/0"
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
  name   = "bastion-sg"

  egress {

    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }
}

variable "ports" {

  type = list(number)

  default = [22, 80, 443]
}

resource "aws_security_group_rule" "bastion_ingress" {

  for_each = toset(var.ports)

  type              = "ingress"

  from_port         = each.value
  to_port           = each.value

  protocol          = "tcp"

  cidr_blocks       = ["0.0.0.0/0"]

  security_group_id = aws_security_group.bastion.id
}

resource "aws_security_group" "private_sg" {

  vpc_id = aws_vpc.vpc1.id
  name   = "private-sg"

  ingress {

    from_port = 22
    to_port   = 22

    protocol = "tcp"

    security_groups = [
      aws_security_group.bastion.id
    ]
  }

  egress {

    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "bastion_host" {

  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  subnet_id = aws_subnet.public_subnet.id

  vpc_security_group_ids = [
    aws_security_group.bastion.id
  ]

  associate_public_ip_address = true

  key_name = "iyas-private"

  tags = {
    Name = "bastion-host"
  }
}

resource "aws_instance" "private_instance" {

  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  subnet_id = aws_subnet.private_subnet.id

  vpc_security_group_ids = [
    aws_security_group.private_sg.id
  ]

  associate_public_ip_address = false

  key_name = "iyas-private"

  tags = {
    Name = "private"
  }
}