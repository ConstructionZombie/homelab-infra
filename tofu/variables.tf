variable "proxmox_endpoint" {
  type        = string
  description = "Proxmox API URL, for example https://192.168.1.50:8006/"
}

variable "proxmox_api_token" {
  type        = string
  sensitive   = true
  description = "API token in the form terraform@pve!provider=<secret>"
}

variable "proxmox_node" {
  type        = string
  description = "Node name exactly as shown in the Proxmox sidebar"
}

variable "vm_template_id" {
  type        = number
  description = "the ID of the cloud-init template for VMs"
}
variable "container_template_id" {
  type        = number
  description = "the ID of the template for containers"
}

variable "gateway" {
  type    = string
  default = "192.168.0.1"
}

variable "ssh_public_key" {
  type        = string
  description = "Public key for containers; the VMs already get theirs from the template"
}

variable "dns_servers" {
  type = list(string)
}
