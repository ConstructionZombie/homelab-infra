resource "proxmox_virtual_environment_vm" "node" {
  for_each    = var.vms
  name        = each.key
  vm_id       = each.value.id
  node_name   = var.proxmox_node
  description = "Managed by Homelab repo"
  tags        = each.value.tags

  clone {
    vm_id = var.vm_template_id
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
    dns {
      domain  = "home.arpa"
      servers = var.dns_servers
    }
  }

  agent { enabled = true }
}

resource "proxmox_virtual_environment_container" "dns" {
  node_name     = var.proxmox_node
  vm_id         = 103
  unprivileged  = true
  start_on_boot = true
  description   = "Managed by Homelab repo"
  tags          = ["dns"]


  clone {
    vm_id = var.container_template_id
  }

  cpu {
    cores = 1
  }

  memory {
    dedicated = 256
  }

  disk {
    datastore_id = "local-lvm"
    size         = 4
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  initialization {
    hostname = "dns"
    ip_config {
      ipv4 {
        address = "192.168.0.200/24" #TODO: un-magic this over to the var.dns_server when ansible is available
        gateway = var.gateway
      }
    }
    user_account {
      keys = [var.ssh_public_key]
    }
  }
}

output "inventory" {
  value = merge(
    { for name, vm in var.vms : name => vm.ip },
    { "dns" = "192.168.0.200" } #TODO: un-magic this over to the var.dns_server when ansible is available
  )
}
