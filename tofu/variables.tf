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

variable "template_id" {
  type        = integer
  description = "the ID of the cloud-init template"
}

variable "gateway" {
  type    = string
  default = "192.168.0.1"
}
