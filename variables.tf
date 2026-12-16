variable "lb_backend_address_pools" {
  description = <<EOT
Map of lb_backend_address_pools, attributes below
Required:
    - loadbalancer_id
    - name
Optional:
    - synchronous_mode
    - virtual_network_id
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - tunnel_interface (block):
        - identifier (required)
        - port (required)
        - protocol (required)
        - type (required)
EOT

  type = map(object({
    loadbalancer_id    = string
    name               = string
    synchronous_mode   = optional(string)
    virtual_network_id = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    tunnel_interface = optional(list(object({
      identifier = number
      port       = number
      protocol   = string
      type       = string
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.lb_backend_address_pools : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_backend_address_pools : (
        can(regex("^(/[^/]+/[^/]+)+$", v.loadbalancer_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_backend_address_pools : (
        v.synchronous_mode == null || (contains(["Automatic", "Manual"], v.synchronous_mode))
      )
    ])
    error_message = "must be one of: \"Automatic\", \"Manual\""
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_backend_address_pools : (
        v.tunnel_interface == null || alltrue([for item in v.tunnel_interface : (contains(["External", "Internal", "None"], item.type))])
      )
    ])
    error_message = "must be one of: \"External\", \"Internal\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_backend_address_pools : (
        v.tunnel_interface == null || alltrue([for item in v.tunnel_interface : (contains(["Native", "None", "VXLAN"], item.protocol))])
      )
    ])
    error_message = "must be one of: \"Native\", \"None\", \"VXLAN\""
  }
  validation {
    condition = alltrue([
      for k, v in var.lb_backend_address_pools : (
        v.virtual_network_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.virtual_network_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
}

