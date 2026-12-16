variable "automation_webhooks" {
  description = <<EOT
Map of automation_webhooks, attributes below
Required:
    - automation_account_name
    - expiry_time
    - name
    - resource_group_name
    - runbook_name
Optional:
    - enabled
    - parameters
    - run_on_worker_group
    - uri
    - uri_key_vault_id (with uri_key_vault_secret_name, reads uri from Key Vault instead)
    - uri_key_vault_secret_name (with uri_key_vault_id, reads uri from Key Vault instead)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    automation_account_name   = string
    expiry_time               = string
    name                      = string
    resource_group_name       = string
    runbook_name              = string
    enabled                   = optional(bool)
    parameters                = optional(map(string))
    run_on_worker_group       = optional(string)
    uri                       = optional(string)
    uri_key_vault_id          = optional(string)
    uri_key_vault_secret_name = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        (v.uri_key_vault_id == null) == (v.uri_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both uri_key_vault_id and uri_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z]{4,48}[0-9a-zA-Z]$", v.automation_account_name))
      )
    ])
    error_message = "The account name must start with a letter or number.  The account name can contain letters, numbers, and dashes. The final character must be a letter or a number. The account name length must be from 6 to 50 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_webhooks : (
        can(regex("^[0-9a-zA-Z][-_0-9a-zA-Z]{0,62}$", v.runbook_name))
      )
    ])
    error_message = "The name can contain only letters, numbers, underscores and dashes. The name must begin with a letter. The name must be less than 64 characters."
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

