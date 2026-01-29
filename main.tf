#---------------
# Load balancer
#---------------
data "azurerm_client_config" "current" {}

resource "azurerm_lb" "lb" {
  name                = var.lb_name
  location            = var.location
  resource_group_name = var.resource_group_name
  edge_zone           = try(var.edge_zone, null)

  dynamic "frontend_ip_configuration" {
    for_each = try(var.frontend_ip_configuration, {}) != {} ? [var.frontend_ip_configuration] : []
    content {
      name                                               = frontend_ip_configuration.value.name
      zones                                              = lookup(frontend_ip_configuration.value, "zones", [])
      subnet_id                                          = lookup(frontend_ip_configuration.value, "public_ip_address_id", null) == null ? lookup(frontend_ip_configuration.value, "subnet_id", null) : null
      gateway_load_balancer_frontend_ip_configuration_id = lookup(frontend_ip_configuration.value, "gateway_load_balancer_frontend_ip_configuration_id", null)
      private_ip_address                                 = lookup(frontend_ip_configuration.value, "subnet_id", null) == null ? null : lookup(frontend_ip_configuration.value, "private_ip_address", null)
      private_ip_address_allocation                      = lookup(frontend_ip_configuration.value, "private_ip_address_allocation", null)
      private_ip_address_version                         = lookup(frontend_ip_configuration.value, "private_ip_address_version", "IPv4")
      public_ip_address_id                               = lookup(frontend_ip_configuration.value, "subnet_id", null) == null ? lookup(frontend_ip_configuration.value, "public_ip_address_id", null) : null
      public_ip_prefix_id                                = lookup(frontend_ip_configuration.value, "public_ip_prefix_id", null)
    }
  }

  sku      = try(var.sku, "Standard")
  sku_tier = try(var.sku_tier, "Regional")

  tags = var.tags
  lifecycle {
    ignore_changes = [
      tags["creation_timestamp"],
      frontend_ip_configuration.0.private_ip_address_version
    ]
  }
}

#---------------
# Backend pools
#---------------
resource "azurerm_lb_backend_address_pool" "backend_pool" {
  name            = var.backend_pool_name
  loadbalancer_id = azurerm_lb.lb.id
}

resource "azurerm_lb_backend_address_pool_address" "backend_address_pool_address" {
  for_each                            = var.backend_address_pool_address
  name                                = each.value.name
  backend_address_pool_id             = resource.azurerm_lb_backend_address_pool.backend_pool.id
  virtual_network_id                  = try(var.virtual_network_id, null)
  ip_address                          = lookup(each.value, "ip_address", null)
  backend_address_ip_configuration_id = lookup(each.value, "backend_address_ip_configuration_id", null)
}

#---------------
# Health probes
#---------------
resource "azurerm_lb_probe" "lb_probe" {
  for_each            = var.lb_probe
  name                = each.key
  loadbalancer_id     = azurerm_lb.lb.id
  protocol            = lookup(each.value, "protocol", null)
  port                = each.value.port
  probe_threshold     = lookup(each.value, "probe_threshold", 1)
  request_path        = each.value.protocol == "Tcp" ? "" : each.value.request_path
  interval_in_seconds = lookup(each.value, "interval_in_seconds", null)
  number_of_probes    = lookup(each.value, "number_of_probes", 2)
}

#----------------------
# Load balancing rules
#----------------------
resource "azurerm_lb_rule" "lb_rule" {
  for_each                       = var.lb_rule
  name                           = each.key
  loadbalancer_id                = azurerm_lb.lb.id
  frontend_ip_configuration_name = azurerm_lb.lb.frontend_ip_configuration[0].name
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.backend_pool.id]
  probe_id                       = azurerm_lb_probe.lb_probe[each.value.probe_key].id
  enable_floating_ip             = lookup(each.value, "enable_floating_ip", false)
  idle_timeout_in_minutes        = lookup(each.value, "idle_timeout_in_minutes", 4)
  load_distribution              = lookup(each.value, "load_distribution", null)
  disable_outbound_snat          = lookup(each.value, "disable_outbound_snat", false)
  enable_tcp_reset               = lookup(each.value, "enable_tcp_reset", null)
}

#-------------------
# Inbound NAT rules
#-------------------
# resource "azurerm_lb_nat_rule" "lb_nat_rule" { # Not required in this scenario
#   for_each                       = var.lb_nat_rule
#   name                           = each.key
#   resource_group_name            = azurerm_lb.lb.resource_group_name
#   loadbalancer_id                = azurerm_lb.lb.id
#   frontend_ip_configuration_name = azurerm_lb.lb.frontend_ip_configuration[0].name
#   protocol                       = each.value.protocol
#   frontend_port                  = lookup(each.value, "frontend_port", null)
#   backend_port                   = each.value.backend_port
#   frontend_port_start            = lookup(each.value, "frontend_port_start", null)
#   frontend_port_end              = lookup(each.value, "frontend_port_end", null)
#   backend_address_pool_id        = azurerm_lb_backend_address_pool.backend_pool.id
#   idle_timeout_in_minutes        = lookup(each.value, "idle_timeout_in_minutes", 4)
#   enable_floating_ip             = lookup(each.value, "enable_floating_ip", false)
#   enable_tcp_reset               = lookup(each.value, "enable_tcp_reset", null)
# }

#----------------
# Outbound rules
#----------------
resource "azurerm_lb_outbound_rule" "lb_outbound_rule" {
  for_each                 = var.lb_outbound_rule
  name                     = each.key
  loadbalancer_id          = azurerm_lb.lb.id
  backend_address_pool_id  = azurerm_lb_backend_address_pool.backend_pool.id
  protocol                 = each.value.protocol
  enable_tcp_reset         = lookup(each.value, "enable_tcp_reset", null)
  allocated_outbound_ports = lookup(each.value, "allocated_outbound_ports", 1024)
  idle_timeout_in_minutes  = lookup(each.value, "idle_timeout_in_minutes", 4)

  frontend_ip_configuration {
    name = azurerm_lb.lb.frontend_ip_configuration[0].name
  }
}