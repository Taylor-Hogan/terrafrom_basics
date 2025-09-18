variable "name" {
  description = "Base name used for tagging resources"
  type        = string
}

variable "Owner" {
  description = "Owner of the resource (used in tags)"
  type        = string
}


variable "ami_id" {
  default = "ami-0b09ffb6d8b58ca91"
}

variable "instance_type" {
  default = "t2.micro"
}
variable "vpc_id" {
  type = string
}
variable "private_security_group_id" {
  default = "sg-0cbbc905712a768c9"
}
variable "jump_security_group_id" {
  default = ""
}
variable "private_subnet_id" {
  description = "private subnet for testing"
  default     = "subnet-0c1855396d35e3d1d"
}

variable "public_subnet_id" {
  description = "private subnet for testing"
  default     = "subnet-088baa79cc8c19ebf"
}