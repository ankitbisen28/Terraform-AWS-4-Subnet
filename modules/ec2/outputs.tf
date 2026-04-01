output "bastion_id" {
  description = "Bastion host instance ID"
  value       = aws_instance.bastion.id
}

output "bastion_private_ip" {
  description = "Bastion host private IP"
  value       = aws_instance.bastion.private_ip
}

output "bastion_public_ip" {
  description = "Bastion host public IP"
  value       = aws_instance.bastion.public_ip
}

output "private_instance_ids" {
  description = "Private instance IDs"
  value       = aws_instance.private[*].id
}

output "private_instance_private_ips" {
  description = "Private instance private IPs"
  value       = aws_instance.private[*].private_ip
}
