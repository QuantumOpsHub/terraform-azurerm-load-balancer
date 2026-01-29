#---------------
# Load balancer
#---------------
variable "lb_name" {
  description = "(Required) Specifies the name of the Load Balancer. Changing this forces a new resource to be created."
  type        = string
}

variable "resource_group_name" {
  description = "(Required) The name of the Resource Group in which to create the Load Balancer. Changing this forces a new resource to be created."
  type        = string
}

variable "location" {
  description = "(Required) Specifies the supported Azure Region where the Load Balancer should be created. Changing this forces a new resource to be created."
  type        = string
}

variable "edge_zone" {
  description = "(Optional) Specifies the Edge Zone within the Azure Region where this Load Balancer should exist. Changing this forces a new Load Balancer to be created."
  type        = string
  default     = null
}

variable "frontend_ip_configuration" {
  description = "(Optional) One or more frontend_ip_configuration blocks"
  type        = any
  default     = {}
}

variable "sku" {
  description = "(Optional) The SKU of the Azure Load Balancer. Accepted values are Basic, Standard and Gateway. Defaults to Standard. Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "(Optional) sku_tier - (Optional) The SKU tier of this Load Balancer. Possible values are Global and Regional. Defaults to Regional. Changing this forces a new resource to be created."
  type        = string
  default     = null
}

variable "tags" {
  description = "(Optional) A mapping of tags to assign to the resource."
  type        = map(any)
  default     = {}
}

#---------------
# Backend pools
#---------------
variable "backend_pool_name" {
  description = "(Required) Specifies the name of the Backend Address Pool. Changing this forces a new resource to be created."
  type        = string
}

variable "backend_address_pool_address" {
  description = "Backend Address Pool"
  type        = any
  default     = {}
}

variable "virtual_network_id" {
  description = "(Optional) The ID of the Virtual Network within which the Backend Address Pool should exist."
  type        = string
  default     = null
}

#---------------
# Health probes
#---------------
variable "lb_probe" {
  description = "Health Probe"
  type        = any
  default     = {}
}

#----------------------
# Load balancing rules
#----------------------
variable "lb_rule" {
  description = "Load Balancing Rule"
  type        = any
  default     = {}
}

#-------------------
# Inbound NAT rules
#-------------------
variable "lb_nat_rule" {
  description = "Load Balancing Inbound NAT Rule"
  type        = any
  default     = {}
}

#----------------
# Outbound rules
#----------------
variable "lb_outbound_rule" {
  description = "Load Balancing Outbound Rule"
  type        = any
  default     = {}
}