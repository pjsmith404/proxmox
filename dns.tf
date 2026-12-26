resource "proxmox_virtual_environment_file" "dns_config" {
  content_type = "snippets"
  node_name    = "pve"
  datastore_id = "local"

  source_raw {
    data = templatefile("${abspath(path.root)}/user_data/cloud-config.pkrtpl.hcl", {
      hostname           = "dns"
      ssh_authorized_key = trimspace(data.local_file.ssh_public_key.content)
      ansible_pub_key    = var.ansible_pub_key
      user_script_base64 = filebase64("${abspath(path.root)}/user_data/dns.sh")
      user_script_vars = ""
    })
    file_name = "cloud-config-dns.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "dns" {
  name      = "dns"
  node_name = "pve"

  agent {
    enabled = true
  }

  stop_on_destroy = true

  initialization {
    ip_config {
      ipv4 {
        address = "192.168.1.2/24"
        gateway = "192.168.1.1"
      }
      ipv6 {
        address = "dhcp"
      }
    }

    user_data_file_id = proxmox_virtual_environment_file.dns_config.id
  }

  memory {
    dedicated = 1024
  }

  network_device {
    bridge = "vmbr0"
  }

  disk {
    datastore_id = "local-lvm"
    import_from  = proxmox_download_file.debian_cloud_image.id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 20
  }
}
