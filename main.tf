#main.tf

provider "aws" {
  region = "us-east-1"
}

locals {
  volume_tags = {
    Name                             = "${var.name}-volume"
    Owner                            = var.Owner
    Team                             = "Cloud"
    Created                          = formatdate("DD MMM YYYY hh:mm ZZZ", timestamp())
    home-environment-name            = "Production"
    home-life-cyclepolicy            = "Production"
    home-cost-code                   = "1235"
    home-component-name              = "admin-volume"
    home-architecture-component-name = "cdp"
    add-to-ipa                       = "true"
  }

  instance_tags = {
    #Name                             = "${var.name}-instance"
    Owner                            = var.Owner
    Team                             = "Cloud"
    Created                          = formatdate("DD MMM YYYY hh:mm ZZZ", timestamp())
    home-environment-name            = "Production"
    home-life-cyclepolicy            = "Production"
    home-cost-code                   = "1235"
    home-component-name              = "admin-instance"
    home-architecture-component-name = "cdp"
    add-to-ipa                       = "true"
  }
}

#Selecting existing VPC

data "aws_vpc" "existing_vpc" {
  tags = {
    Name = "homelab"
  }
}

#TO DO :


#create VPC (if needed)

#create public subnet
#create private subnet
#create internet gateway
#associate public subnet with internet gateway
#create route table
#associate public route table with internet gateway



#create Jumpp Host security group
# allow ISP IP ONLY INBOUND
resource "aws_security_group" "jumphost" {
  name        = "jumphost-sg"
  description = "jump host sg"
  vpc_id      = data.aws_vpc.existing_vpc.id
  tags = {
    Name = "Jumphost"
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["change.me.change.me/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create ansible  Host security group
# allow ISP IP ONLY INBOUND
resource "aws_security_group" "priv-from-jumphost" {
  name        = "from-jump-sg"
  description = "security group that is only accessed from jump hos"
  vpc_id      = data.aws_vpc.existing_vpc.id
  tags = {
    Name = "traffic from jump host"
  }

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.jumphost.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}



resource "aws_instance" "jumphost-ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.jumphost.id] #[var.jump_security_group_id]
  subnet_id              = var.public_subnet_id
  # ecs_associate_public_ip_address = "true"
  #tags                   = local.instance_tags
  key_name = "svc-automation2"
  tags = {
    Name                             = "jumphost-instance"
    Owner                            = var.Owner
    Team                             = "Cloud"
    Created                          = formatdate("DD MMM YYYY hh:mm ZZZ", timestamp())
    home-environment-name            = "Production"
    home-life-cyclepolicy            = "Production"
    home-cost-code                   = "1235"
    home-component-name              = "admin-instance"
    home-architecture-component-name = "cdp"
    add-to-ipa                       = "true"
  }
  user_data = <<-EOF
#!/bin/bash
sudo hostnamectl set-hostname jumphost-ec2
EOF
}

resource "aws_instance" "private_ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.priv-from-jumphost.id] #[var.private_security_group_id]
  #tags                   = local.instance_tags
  key_name  = "svc-automation2"
  subnet_id = var.private_subnet_id
  tags = {
    Name                             = "ansible-instance"
    Owner                            = var.Owner
    Team                             = "Cloud"
    Created                          = formatdate("DD MMM YYYY hh:mm ZZZ", timestamp())
    home-environment-name            = "Production"
    home-life-cyclepolicy            = "Production"
    home-cost-code                   = "1235"
    home-component-name              = "admin-instance"
    home-architecture-component-name = "cdp"
    use-case                         = "LEARN_ANSIBLE"
    add-to-ipa                       = "true"
  }
  user_data = <<-EOF
              #!/bin/bash
              sudo hostnamectl set-hostname private-ec2-1
              EOF
}
resource "aws_instance" "private_ec2-2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.priv-from-jumphost.id] #[var.private_security_group_id]
  #tags                   = local.instance_tags
  key_name  = "svc-automation2"
  subnet_id = var.private_subnet_id
  tags = {
    Name                             = "ansible-client1"
    Owner                            = var.Owner
    Team                             = "Cloud"
    Created                          = formatdate("DD MMM YYYY hh:mm ZZZ", timestamp())
    home-environment-name            = "Production"
    home-life-cyclepolicy            = "Production"
    home-cost-code                   = "1235"
    home-component-name              = "admin-instance"
    home-architecture-component-name = "cdp"
    use-case                         = "LEARN_ANSIBLE"
    add-to-ipa                       = "true"
  }
  user_data = <<-EOF
              #!/bin/bash
              sudo hostnamectl set-hostname private-ec2-2
              EOF
}



