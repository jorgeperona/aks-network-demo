variable "nsg_name" {
  description = "NSG name"
  type        = string
  default     = null
}

variable "location" {
  description = "Location for NSG"
  type        = string
  default     = null
}

variable "endpoint_network_policies" {
  description = "Private endpoint network policies for the subnet"
  type        = string
  default     = "Enabled"
  validation {
    condition     = contains(["Enabled", "Disabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"], var.endpoint_network_policies)
    error_message = "The endpoint_network_policies must be one of: Enabled, Disabled, NetworkSecurityGroupEnabled, RouteTableEnabled."
  }
}

variable "enable_nsg" {
  description = "Enable NSG creation and association for this subnet"
  type        = bool
  default     = false
}

variable "outbound_access_enabled" {
  description = "Enable default outbound access for the subnet"
  type        = bool
  default     = false
}

variable "nsg_rule_deny" {
  description = "If true, create deny_all rule. If false, allow_all."
  type        = bool
  default     = false
}
variable "name" {
  description = "Subnet name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "virtual_network_name" {
  description = "VNet name"
  type        = string
}

variable "address_prefixes" {
  description = "Address prefixes for the subnet"
  type        = list(string)
}

variable "delegation" {
  description = "Delegation block (optional)"
  type = object({
    name                      = string
    service_delegation_name   = string
    actions                   = list(string)
  })
  default = null
}
