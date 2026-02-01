output "app_public_ip" {
  description = "IP pública del nodo APP"
  value       = aws_instance.app.public_ip
}

output "app_private_ip" {
  description = "IP privada del nodo APP"
  value       = aws_instance.app.private_ip
}

output "mongo_public_ip" {
  description = "IP pública del nodo MongoDB"
  value       = aws_instance.mongo.public_ip
}

output "mongo_private_ip" {
  description = "IP privada del nodo MongoDB"
  value       = aws_instance.mongo.private_ip
}

output "load_balancer_dns" {
  description = "DNS público del Application Load Balancer"
  value       = aws_lb.mean_alb.dns_name
}

output "nat_gateway_public_ip" {
  description = "IP pública del NAT Gateway (Elastic IP)"
  value       = aws_eip.nat_eip.public_ip
}
