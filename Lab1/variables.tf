variable "region" {
  type = string
}

variable "default_tags" {
  type = map(string)
}

variable "my_ip" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "db_engine" {
  type = string
}

variable "db_instance_class" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type = string
}

variable "sns_email_endpoint" {
  type = string
}

variable "vpc_endpoint_services" {
  type = list(string)
}
