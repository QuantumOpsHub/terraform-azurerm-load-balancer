### Considerations

* Static IP allocation must be used when creating Standard SKU public IP addresses. allocation_method of public ip should be Static when creating a Standard public ip.

* sku of public ip should be "Standard" when azurerm_lb.lb.sku = "Standard".

* `Inbound NAT rules` ==> This resource cannot be used with with virtual machine scale sets, instead use the azurerm_lb_nat_pool resource.

* `Outbound rules` ==> When using this resource, the Load Balancer needs to have a FrontEnd IP Configuration and a Backend Address Pool Attached.