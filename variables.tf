variable "vpc_cidr" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "private_subnet_cidr" {
  type = string
}

variable "private_subnet_name" {
  type = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "public_subnet_name" {
  type = string
}

variable "internet_cidr" {
  type = string
}

variable "allowed_ingress_cidr" {
  type = string
}

variable "ports" {
  type = list(number)
}

variable "ssh_port" {
  type = number
}

variable "bastion_security_group_name" {
  type = string
}

variable "private_security_group_name" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "bastion_instance_type" {
  type = string
}

variable "private_instance_type" {
  type = string
}

variable "key_name" {
  type = string
}

variable "bastion_instance_name" {
  type = string
}

variable "private_instance_name" {
  type = string
}
