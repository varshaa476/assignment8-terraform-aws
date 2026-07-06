provider "aws" {
  region = "ap-southeast-2"
}

resource "aws_security_group" "app_sg" {
  name        = "assignment8-sg"
  description = "Allow SSH, Flask, Express"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app_server" {
  ami                    = "ami-0df585a4f578deee0"  # Amazon Linux 2023, ap-southeast-2
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  key_name               = "2"

  user_data = file("user_data.sh")

  tags = {
    Name = "assignment8-single-ec2"
  }
}

output "public_ip" {
  value = aws_instance.app_server.public_ip
}
