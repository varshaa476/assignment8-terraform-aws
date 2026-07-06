provider "aws" {
  region = "ap-southeast-2"
}

# Security group for Flask backend instance
resource "aws_security_group" "flask_sg" {
  name        = "assignment8-part2-flask-sg"
  description = "Allow SSH and Flask traffic from Express + public"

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

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security group for Express frontend instance
resource "aws_security_group" "express_sg" {
  name        = "assignment8-part2-express-sg"
  description = "Allow SSH and Express traffic"

  ingress {
    from_port   = 22
    to_port     = 22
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

# Flask backend instance
resource "aws_instance" "flask_server" {
  ami                    = "ami-0df585a4f578deee0"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.flask_sg.id]
  key_name               = "2"

  user_data = file("user_data_flask.sh")

  tags = {
    Name = "assignment8-part2-flask"
  }
}

# Express frontend instance
resource "aws_instance" "express_server" {
  ami                    = "ami-0df585a4f578deee0"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.express_sg.id]
  key_name               = "2"

  user_data = templatefile("user_data_express.sh.tpl", {
    flask_ip = aws_instance.flask_server.private_ip
  })

  tags = {
    Name = "assignment8-part2-express"
  }
}

output "flask_public_ip" {
  value = aws_instance.flask_server.public_ip
}

output "express_public_ip" {
  value = aws_instance.express_server.public_ip
}
