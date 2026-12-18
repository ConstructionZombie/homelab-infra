resource "proxmox_virtual_environment_vm" "node" {
  for_each  = var.vms
  name      = each.key
  vm_id     = each.value.id
  node_name = var.proxmox_node

  clone {
    vm_id = var.template_id # the Rocky cloud-init template
    full  = true
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }
  memory { dedicated = each.value.memory }

  disk {
    datastore_id = each.value.datastore
    interface    = "scsi0"
    size         = each.value.disk
  }

  initialization {
    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = var.gateway
      }
    }
    dns { servers = [var.dns_server] }
  }

  agent { enabled = true }
}
