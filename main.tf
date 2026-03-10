provider "aws" {
  region = var.aws_region
}

# 1. VPC and Networking
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  enable_dns_hostnames = true
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.rt.id
}

# 2. Security Groups
resource "aws_security_group" "app_sg" {
  name   = "flask-express-sg"
  vpc_id = aws_vpc.main.id

  # SSH Access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow Express Frontend (3000) from Internet
  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow Flask Backend (5000) from Internet
  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow Inter-instance communication (optional, for direct service-to-service)
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. EC2 Instance - Flask Backend
resource "aws_instance" "flask_backend" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  key_name      = var.key_name

  # ADD THIS LINE:
  user_data_replace_on_change = true # Force re-run of user_data on changes
  user_data              = file("${path.module}/scripts/flask_backend.sh") 

#   user_data = <<-EOF
#               #!/bin/bash
#               apt-get update
#               apt-get install -y python3-pip python3-venv
#               pip3 install flask
#               echo "from flask import Flask; app = Flask(__name__); @app.route('/'); def home(): return 'Flask Backend Running'; app.run(host='0.0.0.0', port=5000)" > app.py
#               nohup python3 app.py &
#               EOF

  tags = { Name = "flask-backend" }
}

# 4. EC2 Instance - Express Frontend
resource "aws_instance" "express_frontend" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  key_name      = var.key_name

  # THIS IS THE KEY:
  # It ensures the IP is available before the script is rendered
  depends_on = [aws_instance.flask_backend]

  # ADD THIS LINE:
  user_data_replace_on_change = true # Force re-run of user_data on changes
  # user_data              = file("${path.module}/scripts/express_frontend.sh") 

  # This reads the file and replaces ${flask_ip} with the real Private IP
  user_data = templatefile("${path.module}/scripts/express_frontend.sh", {
    flask_ip = aws_instance.flask_backend.private_ip
  })

  # user_data = <<-EOF
  #             #!/bin/bash
  #             apt-get update
  #             curl -fsSL https://deb.nodesource.com | bash -
  #             apt-get install -y nodejs
  #             npm install -g express-generator
  #             mkdir -p /app && cd /app
  #             npm init -y
  #             npm install express
  #             echo "const express = require('express'); const app = express(); app.get('/', (req, res) => res.send('Express Frontend Running')); app.listen(3000, '0.0.0.0');" > app.js
  #             node app.js &
  #             EOF

  tags = { Name = "express-frontend" }
}
