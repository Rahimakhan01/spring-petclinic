# -----------------------------
# EC2 Instance for Jenkins
# -----------------------------

# We are using an existing AWS key named "my-key"
# (do NOT recreate a local key)
# So no aws_key_pair resource is needed

# Create a security group for Jenkins server
resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-sg"
  description = "Allow SSH, HTTP, and Jenkins (8080)"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Jenkins"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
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

# Create Jenkins EC2 instance
resource "aws_instance" "jenkins_server" {
  ami                    = "ami-0088a4dc01f0b276f" # Ubuntu 22.04 LTS (ap-south-1)
  instance_type          = "t3.micro"
  key_name               = "my-key" # Use existing key directly
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]

  tags = {
    Name = "Jenkins-Server"
  }

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install openjdk-17-jdk -y
              apt install -y docker.io
              systemctl enable docker
              systemctl start docker
              curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io.key | sudo tee \
                /usr/share/keyrings/jenkins-keyring.asc > /dev/null
              echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
                https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
                /etc/apt/sources.list.d/jenkins.list > /dev/null
              apt update -y
              apt install jenkins -y
              systemctl enable jenkins
              systemctl start jenkins
              EOF
}

output "jenkins_public_ip" {
  description = "Public IP of the Jenkins EC2 instance"
  value       = aws_instance.jenkins_server.public_ip
}
