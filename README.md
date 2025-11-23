# Terraform Infrastructure

This repository contains all Terraform code for provisioning:
- Azure DNS zone (dayzerosolutionsafrica.co.za)
- DNS A records (web and api)
- AKS GitOps bootstrap
- EKS cluster (optional)

---

## Folder Structure

infrastructure/
dns/
aks/
eks/

Each folder is a standalone Terraform configuration.

---

## Usage

Initialize Terraform:
terraform init

Validate:
terraform validate

Apply:
terraform apply

Destroy:
terraform destroy

---

## terraform.tfvars example

create_resource_group = true
resource_group_name   = "rg-dns-dayzerosolutions"
resource_group_location = "eastus"

zone_name = "dayzerosolutionsafrica.co.za"

load_balancer_ip = "20.50.60.70"
ttl = 300

---

## Outputs

Terraform will generate:

azure_dns_nameservers
web_fqdn
api_fqdn
ingress_lb_ip
zone_name

These integrate with GitOps.

---

## DNS Delegation

At your domain registrar, set these nameservers:

ns1-06.azure-dns.com.
ns2-06.azure-dns.net.
ns3-06.azure-dns.org.
ns4-06.azure-dns.info.

---

## Requirements

- Terraform 1.3+
- Azure CLI
- kubectl
- helm

---

## Remote State (optional)

backend "azurerm" {
  resource_group_name  = "rg-tfstate"
  storage_account_name = "tfstateprod"
  container_name       = "state"
  key                  = "dns.terraform.tfstate"
}

---

## License

MIT
