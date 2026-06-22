variable "subscription_id" {
  type = string
  description = "subscription_id"
}

variable "rg_name" {
  type = string
  description = "name of the resource group"
}

variable "location" {
  type = string
  description = "location"
}

variable "vnet_name" {
  type = string
  description = "name of the virtual network"
}

variable "vnet_address_space" {
  type = list(string)
  description = "address space of vnet"
}

variable "frontend_subnet_name" {
  type = string
  description = "name of the frontend subnet"
}

variable "frontend_subnet_address_prefix" {
  type = list(string)
  description = "address prefix of the frontend subnet"
}

variable "bastion_subnet_name" {
  type = string
  description = "name of the bastion subnet"
}

variable "bastion_subnet_address_prefix" {
  type = list(string)
  description = "address prefix of the bastion subnet"
}

variable "frontend_nsg_name" {
  type = string
  description = "name of the frontend NSG"
}

variable "bastion_public_ip_name" {
  type = string
  description = "name of the public ip of bastion"
}

variable "bastion_host_name" {
  type = string
  description = "name of the bastion host"
}

variable "nic1_name" {
  type = string
  description = "name of the nic 1"
}

variable "nic2_name" {
  type = string
  description = "name of the nic 2"
}

variable "vm1_name" {
  type = string
  description = "name of the vm1"
}

variable "vm2_name" {
  type = string
  description = "name of the vm2"
}

variable "username_vm1" {
  type = string
  description = "username of vm1"
}

variable "username_vm2" {
  type = string
  description = "username of vm2"
}

variable "vm1_password" {
  type = string
  description = "password of vm1"
  sensitive = true
}

variable "vm2_password" {
  type = string
  description = "password of vm2"
  sensitive = true
}

variable "nat_name" {
  type = string
  description = "name of the nat"
}

variable "nat_public_ip_name" {
  type = string
  description = "nat public ip name"
}

variable "loadbalancer_name" {
  type = string
  description = "name of the load balancer"
}

variable "frontend_ip_conf_name" {
  type = string
  description = "name of the frontend ip config"
}

variable "lb_public_ip_name" {
  type = string
  description = "name of the public ip for loadbalancer"
}

variable "lb_backend_address_pool_name" {
  type = string
  description = "backend pool for external load balancer"
}

variable "lb_probe_name" {
  type = string
  description = "name of the lb health probe"
}

variable "lb_rule_name" {
  type = string
  description = "name of the lb rule"
}

variable "nic1_ip_conf_name" {
  type = string
  description = "nic 1 ip conf name"
}

variable "nic2_ip_conf_name" {
  type = string
  description = "nic 2 ip conf name"
}