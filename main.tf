terraform {
  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "2.9.11"
    }
  }
}
variable "proxmox_api" {}
variable "proxmox_token_id" {}
variable "proxmox_token_secret" {}
variable "proxmox_node" {}
variable "vm_id" {}
variable "vm_name" {}
variable "vm_ip" {}
variable "clone" {}

provider "proxmox" {
  pm_api_url          = var.proxmox_api
  pm_api_token_id     = var.proxmox_token_id
  pm_api_token_secret = var.proxmox_token_secret
  pm_tls_insecure     = true
}

resource "proxmox_vm_qemu" "lab_vm" {
  name        = var.vm_name
  target_node = var.proxmox_node
  vmid        = var.vm_id
  full_clone  = true
  clone = var.clone
  cores       = 2
  sockets     = 1
  memory      = 2048
  cpu         = "host"
  bios        = "seabios"
  scsihw      = "virtio-scsi-pci"
  bootdisk    = "scsi0"
  boot        = "c"

  disk {
    type    = "scsi"
    storage = "ZFSSD-AE"
    size    = "60G"
  }

  network {
    model   = "virtio"
    bridge  = "vmbr0"
  }

  ipconfig0 = "ip=${var.vm_ip}/24,gw=192.168.1.1"

  ciuser     = "admin"
  cipassword = "changeme"
  sshkeys    = <<EOF
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCx7Ubzu2HXLnkmhNcKwYQwqTOIHXPoZbxxrvmiMCnFlhH3qmZ3u/VIvuGQ4W37PFeWw5jXMhKrUMpdwUQcW5QqRvLZ226tv9gpVs5OaFt0Ygg8YK6ATCKeHtWP7MbKS5y3Y40H4CFUNIV/MFbtyAbdjHct9vEdr6mwq/Ksa9e+la3rlgjNiqIGrpRz1gKmQVTj3uCa0B8tTj7ZHR2NgCGjrDRHJkIYfZJAwJ2pznzAnRDYjo+gRn+PGHI9dwL611MfhMjn0wym/LMAG9ZCzhG4BzUZNumjyRIJ45D+It3VTkmw+IVDxiLwWJUcL9cxDHcdGe22Iuoy1dmQCnbTAmIPj/pKIdqpx+6jmJN4XMVdhUNWlR/8gXysoBzCM2opiK6JctGIWnmsNL4sJVWpr7N6tRGLLs1xB+PVOFZB9fn4tInNCGXaJIOO5/TcMFUU1vL4UYO5e0vTcQbhEQoreqUkQAh9lS7Qx9aT6bOjhYa6/ILaTiquiQP2sWthJh5mVdDlpmyiKcBNWRldv3Wkg7kQkiceD/uZvyeutQzFRrg5fyZCfIkUUreHWvL/BChih6GpMiHUSUaXTWCVKUzYoQGJW62aDndLblGoabZODQptYrfZW9fL2cdRBWecsN9n1tjrFvSF7V8OEpowNj5tKOTZW8wKniaErIdzot3P5fkEew== root@gitLab
EOF

  onboot = true
  agent  = 1
}
