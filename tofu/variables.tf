variable "proxmox_endpoint" {
  type        = string
  description = "Proxmox API URL, for example https://192.168.1.50:8006/"
}

variable "proxmox_api_token" {
  type        = string
  sensitive   = true
  description = "API token in the form terraform@pve!provider=<secret>"
}
