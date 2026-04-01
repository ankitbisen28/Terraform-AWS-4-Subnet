output "security_group_id" {
  description = "Default security group ID"
  value       = aws_security_group.default.id
}

output "security_group_name" {
  description = "Default security group name"
  value       = aws_security_group.default.name
}
