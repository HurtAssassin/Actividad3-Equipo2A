
// We define the Key Pair name variable for SSH access
variable "key_name" {
  description = "Nombre del Key Pair para SSH"
  type        = string
}

variable "ssh_cidr" {
  description = "CIDR block allowed to SSH (e.g. your_public_ip/32)"
  type        = string
  default     = "0.0.0.0/32"
}
