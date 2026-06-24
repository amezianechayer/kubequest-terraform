terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

# ── Instances existantes (data sources) ───────────────────────────────
data "aws_instance" "kube1" {
  instance_id = "i-05043d9d98e11ffcd"
}

data "aws_instance" "kube2" {
  instance_id = "i-010df278258410602"
}

data "aws_instance" "ingress" {
  instance_id = "i-00e7fb3f33819de68"
}

data "aws_instance" "monitoring" {
  instance_id = "i-0681fe6d3263d5979"
}

# ── Génération inventory Ansible ──────────────────────────────────────
resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../kubequest-ansible/inventory/hosts.ini"
  content  = templatefile("${path.module}/inventory.tftpl", {
    kube1_ip      = data.aws_instance.kube1.public_ip
    kube2_ip      = data.aws_instance.kube2.public_ip
    ingress_ip    = data.aws_instance.ingress.public_ip
    monitoring_ip = data.aws_instance.monitoring.public_ip
    kube1_priv_ip = data.aws_instance.kube1.private_ip
  })
}

# ── Outputs ───────────────────────────────────────────────────────────
output "kube1_public_ip" {
  value = data.aws_instance.kube1.public_ip
}

output "kube2_public_ip" {
  value = data.aws_instance.kube2.public_ip
}

output "ingress_public_ip" {
  value = data.aws_instance.ingress.public_ip
}

output "monitoring_public_ip" {
  value = data.aws_instance.monitoring.public_ip
}

output "ssh_command" {
  value = "ssh -i ~/Desktop/kubequest-key.pem ubuntu@${data.aws_instance.kube1.public_ip}"
}

output "mobaxterm_update_command" {
  value = "bash ~/kubequest-update.sh ${data.aws_instance.ingress.public_ip} ${data.aws_instance.kube2.public_ip} ${data.aws_instance.monitoring.public_ip}"
}
