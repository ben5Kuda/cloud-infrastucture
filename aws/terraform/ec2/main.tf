locals {
  # derive private key path by removing a trailing ".pub" from the public-key path
  private_key_path = replace(var.ssh_public_key_path, ".pub", "")
  name             = "cost-saving-vm"
}

# -- Networking (minimal) --
resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name    = "${local.name}-vpc"
    project = local.name
  }
}

resource "aws_subnet" "subnet" {
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  tags = {
    Name = "${local.name}-subnet"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id
  tags   = { Name = "${local.name}-igw" }
}

resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "${local.name}-rt" }
}

resource "aws_route_table_association" "rta" {
  subnet_id      = aws_subnet.subnet.id
  route_table_id = aws_route_table.rt.id
}

# -- Security Group (only SSH) --
resource "aws_security_group" "sg" {
  name        = "${local.name}-sg"
  description = "Allow SSH inbound"
  vpc_id      = aws_vpc.vpc.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # change to your IP for better security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name}-sg" }
}

# -- Key pair from local public key --
resource "aws_key_pair" "deployer" {
  key_name   = "${local.name}-key"
  public_key = file(var.ssh_public_key_path)
}

# -- Find a recent Ubuntu LTS AMI (x86_64) at apply time --
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -- EC2 instance (small, cheap) --
resource "aws_instance" "vm" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.deployer.key_name
  subnet_id                   = aws_subnet.subnet.id
  vpc_security_group_ids      = [aws_security_group.sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size           = 30
    volume_type           = "gp2"
    delete_on_termination = true
  }

  tags = {
    Name        = "${local.name}-vm"
    environment = "dev"
    cost        = "low"
  }
}
