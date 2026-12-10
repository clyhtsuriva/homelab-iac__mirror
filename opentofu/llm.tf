resource "proxmox_virtual_environment_vm" "llm_server" {
  vm_id       = 104
  name        = "llm-server"
  description = "GPU-accelerated local LLM inference server."
  node_name   = var.proxmox_node
  tags        = ["ubuntu", "docker", "llm", "gpu"]

  started = true
  on_boot = true
  machine = "q35"
  bios    = "seabios"

  clone {
    vm_id = var.ubuntu_server_noble_packer_image_id
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores   = 8
    sockets = 1
    type    = "host"
  }

  memory {
    dedicated = 16384
    floating  = 0
  }

  disk {
    interface    = "virtio0"
    datastore_id = "local-lvm"
    size         = 80
    discard      = "on"
    iothread     = true
  }

  hostpci {
    device  = "hostpci0"
    mapping = "rtx5070"
    pcie    = true
    xvga    = false
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "192.168.1.151/24"
        gateway = "192.168.1.1"
      }
    }

    user_account {
      username = var.vm_username
      keys     = [var.ssh_public_key]
    }
  }
}
