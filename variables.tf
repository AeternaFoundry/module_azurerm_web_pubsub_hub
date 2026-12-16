variable "web_pubsub_hubs" {
  description = <<EOT
Map of web_pubsub_hubs, attributes below
Required:
    - name
    - web_pubsub_id
Optional:
    - anonymous_connections_enabled
    - event_handler (block):
        - auth (optional, block):
            - managed_identity_id (required)
        - system_events (optional)
        - url_template (required)
        - user_event_pattern (optional)
    - event_listener (block):
        - eventhub_name (required)
        - eventhub_namespace_name (required)
        - system_event_name_filter (optional)
        - user_event_name_filter (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                          = string
    web_pubsub_id                 = string
    anonymous_connections_enabled = optional(bool)
    event_handler = optional(list(object({
      auth = optional(object({
        managed_identity_id = string
      }))
      system_events      = optional(set(string))
      url_template       = string
      user_event_pattern = optional(string)
    })))
    event_listener = optional(list(object({
      eventhub_name            = string
      eventhub_namespace_name  = string
      system_event_name_filter = optional(list(string))
      user_event_name_filter   = optional(list(string))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        can(regex("^[A-Za-z][A-Za-z0-9_`,.\\[\\]]{0,127}$", v.name))
      )
    ])
    error_message = "The web pubsub hub name can contain only letters, numbers and special characters including `,` , `_` , `.` , `[` ,` . The first character must be a letter. The value must be between 1 and 128 characters long."
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_handler == null || alltrue([for item in v.event_handler : (length(item.url_template) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_handler == null || alltrue([for item in v.event_handler : (item.user_event_pattern == null || (length(item.user_event_pattern) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_handler == null || alltrue([for item in v.event_handler : (item.system_events == null || (alltrue([for x in item.system_events : contains(["connect", "connected", "disconnected"], x)])))])
      )
    ])
    error_message = "must be one of: \"connect\", \"connected\", \"disconnected\""
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_handler == null || alltrue([for item in v.event_handler : (item.auth == null || (length(item.auth.managed_identity_id) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_listener == null || alltrue([for item in v.event_listener : (item.system_event_name_filter == null || (alltrue([for x in item.system_event_name_filter : contains(["connected", "disconnected"], x)])))])
      )
    ])
    error_message = "must be one of: \"connected\", \"disconnected\""
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_listener == null || alltrue([for item in v.event_listener : (can(regex("^[a-zA-Z][-a-zA-Z0-9]{4,48}[a-zA-Z0-9]$", item.eventhub_namespace_name)))])
      )
    ])
    error_message = "The namespace name can contain only letters, numbers and hyphens. The namespace must start with a letter, and it must end with a letter or number and be between 6 and 50 characters long."
  }
  validation {
    condition = alltrue([
      for k, v in var.web_pubsub_hubs : (
        v.event_listener == null || alltrue([for item in v.event_listener : (can(regex("^[a-zA-Z0-9]([-._a-zA-Z0-9]{0,254}[a-zA-Z0-9])?$", item.eventhub_name)))])
      )
    ])
    error_message = "The event hub name can contain only letters, numbers, periods (.), hyphens (-),and underscores (_), up to 256 characters, and it must begin and end with a letter or number."
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

