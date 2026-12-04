resource "aws_vpc" "projectVpc" {
  cidr_block = var.cidr

}

resource "aws_subnet" "sub1" {
  vpc_id                  = aws_vpc.projectVpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

}
resource "aws_subnet" "sub2" {
  vpc_id                  = aws_vpc.projectVpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

}

resource "aws_internet_gateway" "projectigw" {
  vpc_id = aws_vpc.projectVpc.id
}
resource "aws_route_table" "RT" {
  vpc_id = aws_vpc.projectVpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.projectigw.id
  }

}
resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.sub1.id
  route_table_id = aws_route_table.RT.id

}
resource "aws_route_table_association" "rta2" {
  subnet_id      = aws_subnet.sub2.id
  route_table_id = aws_route_table.RT.id

}
resource "aws_security_group" "websg" {
  name   = "web"
  vpc_id = aws_vpc.projectVpc.id
  ingress {
    description = "HTTP from vpc"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "web-sg"
  }
}
resource "aws_s3_bucket" "project" {
  bucket = "harshaawsprojectlearning"

}
resource "aws_instance" "webserver1" {
  ami                    = "ami-000d209a4fc9822c4"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.websg.id]
  subnet_id              = aws_subnet.sub1.id

}
resource "aws_instance" "webserver2" {
  ami                    = "ami-000d209a4fc9822c4"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.websg.id]
  subnet_id              = aws_subnet.sub2.id

}

#create load balancer

resource "aws_lb" "myalb" {
  name               = "myalb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.websg.id]
  subnets            = [aws_subnet.sub1.id, aws_subnet.sub2.id]

  tags = {
    name = "web"
  }
}
resource "aws_lb_target_group" "mytargetlb" {
  name     = "mytg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.projectVpc.id

  health_check {
    path = "/"
    port = "traffic-port"
  }

}
resource "aws_lb_target_group_attachment" "attach1" {
  target_group_arn = aws_lb_target_group.mytargetlb.arn
  target_id        = aws_instance.webserver1.id
  port             = 80

}
resource "aws_lb_target_group_attachment" "attach2" {
  target_group_arn = aws_lb_target_group.mytargetlb.arn
  target_id        = aws_instance.webserver2.id
  port             = 80

}
resource "aws_lb_listener" "listner" {
  load_balancer_arn = aws_lb.myalb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    target_group_arn = aws_lb_target_group.mytargetlb.arn
    type             = "forward"

  }

}
output "loadbalancerns" {
  value = aws_lb.myalb.dns_name

}