# EC2 instance ID
output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.vps.id
}

# EC2 public IP
output "instance_public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = aws_instance.vps.public_ip
}

# EC2 public DNS
output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.vps.public_dns
}

# EC2 instance type
output "instance_type" {
  description = "EC2 instance type"
  value       = aws_instance.vps.instance_type
}

# SSH command
output "ssh_command" {
  description = "Command to connect to the Ubuntu instance"
  value       = "ssh -i <path-to-private-key.pem> ubuntu@${aws_instance.vps.public_ip}"
}
