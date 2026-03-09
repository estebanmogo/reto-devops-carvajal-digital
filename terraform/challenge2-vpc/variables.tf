variable "aws_region" {
  description = "Region de AWS donde se desplegara la VPC."
  type        = string
}

variable "name_prefix" {
  description = "Prefijo para el nombrado de recursos."
  type        = string
  default     = "reto-devops"
}

variable "vpc_cidr" {
  description = "Bloque CIDR principal de la VPC."
  type        = string
}

variable "availability_zones" {
  description = "Lista opcional de tres zonas de disponibilidad."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.availability_zones) == 0 || length(var.availability_zones) == 3
    error_message = "Debes omitir availability_zones o definir exactamente 3 zonas."
  }
}

variable "public_subnet_cidrs" {
  description = "Tres CIDRs para las subnets publicas."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "Debes definir exactamente 3 CIDRs para public_subnet_cidrs."
  }
}

variable "private_subnet_cidrs" {
  description = "Tres CIDRs para las subnets privadas."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == 3
    error_message = "Debes definir exactamente 3 CIDRs para private_subnet_cidrs."
  }
}

variable "tags" {
  description = "Tags adicionales para todos los recursos."
  type        = map(string)
  default     = {}
}

