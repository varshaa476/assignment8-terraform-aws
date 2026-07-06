# Assignment 8 — Terraform + AWS Deployment (Flask + Express)

Deploys a Flask backend and Express frontend across three configurations using Terraform.

## Part 1: Single EC2 Instance
Both Flask (port 5000) and Express (port 3000) run on one EC2 instance, installed and started via a `user_data` script.

**Deploy:**
```bash
cd part1-single-ec2
terraform init
terraform apply
```

## Part 2: Separate EC2 Instances
Flask and Express run on two separate EC2 instances. Express is configured (via Terraform's `templatefile`) to call Flask's private IP.

**Deploy:**
```bash
cd part2-separate-ec2
terraform init
terraform apply
```

## Part 3: Docker + ECR + ECS + ALB
Flask and Express are containerized, pushed to ECR, and run as ECS Fargate services behind an Application Load Balancer. The ALB routes port 80 → Express and port 5000 → Flask.

**Deploy:**
```bash
cd part3-docker-ecs
terraform init
terraform apply
```

Then build and push Docker images:
```bash
aws ecr get-login-password --region ap-southeast-2 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.ap-southeast-2.amazonaws.com

cd flask-app
docker build -t assignment8-flask .
docker tag assignment8-flask:latest <account-id>.dkr.ecr.ap-southeast-2.amazonaws.com/assignment8-flask:latest
docker push <account-id>.dkr.ecr.ap-southeast-2.amazonaws.com/assignment8-flask:latest

cd ../express-app
docker build -t assignment8-express .
docker tag assignment8-express:latest <account-id>.dkr.ecr.ap-southeast-2.amazonaws.com/assignment8-express:latest
docker push <account-id>.dkr.ecr.ap-southeast-2.amazonaws.com/assignment8-express:latest
```

## Tech Stack
- Terraform (AWS provider)
- Flask (Python) — backend API
- Express (Node.js) — frontend
- Docker, ECR, ECS Fargate, Application Load Balancer (Part 3)
