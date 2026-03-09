output "alb_dns_name" {
  description = "DNS publico del Application Load Balancer."
  value       = aws_lb.this.dns_name
}

output "application_url" {
  description = "URL base para acceder a la aplicacion desplegada."
  value       = "http://${aws_lb.this.dns_name}"
}

output "ecs_cluster_name" {
  description = "Nombre del cluster ECS."
  value       = aws_ecs_cluster.this.name
}

output "ecs_service_name" {
  description = "Nombre del servicio ECS."
  value       = aws_ecs_service.this.name
}

