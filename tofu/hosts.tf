variable "vms" {
  description = "Map of VM hosts to configure upon."
  type        = map(any)
  default = {
    runner = {
      id        = 101,
      cores     = 2,
      memory    = 2048,
      disk      = 20,
      ip        = "192.168.0.201",
      datastore = "local-lvm"
      tags      = ["cd"]
    }
    k8s-cp1 = {
      id        = 110,
      cores     = 2,
      memory    = 4096,
      disk      = 30,
      ip        = "192.168.0.210",
      datastore = "local-lvm"
      tags      = ["k8s", "control-plane"]
    }
    k8s-worker1 = {
      id        = 111,
      cores     = 2,
      memory    = 6144,
      disk      = 40,
      ip        = "192.168.0.211",
      datastore = "local-lvm"
      tags      = ["k8s", "worker"]
    }
    k8s-worker2 = {
      id        = 112,
      cores     = 2,
      memory    = 6144,
      disk      = 40,
      ip        = "192.168.0.212",
      datastore = "local-lvm"
      tags      = ["k8s", "worker"]
    }
  }
}
