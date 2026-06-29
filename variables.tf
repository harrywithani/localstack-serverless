variable "proxmox_api_url" {
  type        = string
  description = "URL for the Proxmox API (e.g., https://192.168.1.100:8006/api2/json)"
}

variable "pm_user" {
  type    = string
  default = "root@pam"
}

variable "pm_password" {
  type      = string
  sensitive = true
}

variable "target_node" {
  type    = string
  default = "pve" # Default proxmox node name
}

variable "container_count" {
  type    = number
  default = 2
}

variable "instance_type" {
  type        = string
  description = "The mock EC2 instance size"
  default     = "t2.micro"
}

variable "environment" {
  type        = string
  default     = "dev"
}
