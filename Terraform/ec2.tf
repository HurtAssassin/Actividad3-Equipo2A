// MongoDB instance in PRIVATE subnet (no public IP)
resource "aws_instance" "mongo" {
  ami           = "ami-0f403e3180720dd7e" # Amazon Linux 2023 (us-east-1)
  instance_type = "t3.micro"
  subnet_id = aws_subnet.public_a.id
  key_name      = var.key_name

  associate_public_ip_address = true

  vpc_security_group_ids = [aws_security_group.mongo_sg.id]

  tags = {
    Name = "mongo-server"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    exec > >(tee /var/log/user-data.log | logger -t user-data ) 2>&1

    dnf update -y

    cat <<EOT | tee /etc/yum.repos.d/mongodb-org-6.0.repo
    [mongodb-org-6.0]
    name=MongoDB Repository
    baseurl=https://repo.mongodb.org/yum/amazon/2023/mongodb-org/6.0/x86_64/
    gpgcheck=1
    enabled=1
    gpgkey=https://pgp.mongodb.com/server-6.0.asc
    EOT

    dnf install -y mongodb-org
    systemctl start mongod
    systemctl enable mongod

    sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf
    systemctl restart mongod
  EOF
}

# App instance in PUBLIC subnet (behind the ALB)
resource "aws_instance" "app" {
  ami           = "ami-0f403e3180720dd7e"
  instance_type = "t3.medium"
  subnet_id     = aws_subnet.public_a.id
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.app_sg.id]

  tags = {
    Name = "app-server"
  }

  user_data = templatefile("${path.module}/user_data_mean.sh.tftpl", {
    mongo_private_ip = aws_instance.mongo.private_ip
  })
  user_data_replace_on_change = true
}

# Application Load Balancer (ALB)
resource "aws_lb" "mean_alb" {
  name               = "mean-alb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

resource "aws_lb_target_group" "mean_tg" {
  name        = "mean-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.mean_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mean_tg.arn
  }
}

resource "aws_lb_target_group_attachment" "app_attach" {
  target_group_arn = aws_lb_target_group.mean_tg.arn
  target_id        = aws_instance.app.id
  port             = 80
}
