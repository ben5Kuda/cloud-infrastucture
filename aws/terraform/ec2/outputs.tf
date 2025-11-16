output "instance_id" {
  description = "EC2 instance id"
  value       = aws_instance.vm.id
}

output "public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.vm.public_ip
}

output "public_dns" {
  description = "Public DNS of the EC2 instance"
  value       = aws_instance.vm.public_dns
}

output "ssh_command" {
  description = "SSH command to connect to the instance (replace path to private key if needed)"
  value       = "ssh -i ${local.private_key_path} ${var.admin_username}@${aws_instance.vm.public_ip}"
}
