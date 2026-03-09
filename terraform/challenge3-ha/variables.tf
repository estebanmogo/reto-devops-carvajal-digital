variable "aws_region" {
  description = "Region de AWS donde se desplegara la aplicacion."
  type        = string
}

variable "name_prefix" {
  description = "Prefijo para los recursos del challenge 3."
  type        = string
  default     = "reto-devops"
}

variable "vpc_state_path" {
  description = "Ruta al archivo de estado del challenge 2."
  type        = string
}

variable "container_image" {
  description = "Imagen publica a desplegar desde Docker Hub."
  type        = string
}

variable "container_port" {
  description = "Puerto expuesto por la aplicacion dentro del contenedor."
  type        = number
  default     = 3000
}

variable "desired_count" {
  description = "Cantidad deseada de tareas ECS."
  type        = number
  default     = 3
}

variable "task_cpu" {
  description = "CPU de la tarea Fargate."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Memoria en MiB para la tarea Fargate."
  type        = number
  default     = 512
}

variable "health_check_path" {
  description = "Path HTTP para validar la salud de la aplicacion."
  type        = string
  default     = "/health"
}

variable "tags" {
  description = "Tags adicionales para todos los recursos."
  type        = map(string)
  default     = {}
}

