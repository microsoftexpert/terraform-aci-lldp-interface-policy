variable "lldp_interface_policy" {
  description = <<-EOT
    The ACI LLDP interface policy to manage (resource aci_lldp_interface_policy,
    class lldpIfPol, DN uni/infra/lldpIfP-{name}).

    An LLDP interface policy is a fabric access (infra) policy that sets the
    per-port LLDP transmit/receive administrative state and DCBX protocol
    version. It lives directly under `uni/infra` — it has no tenant, VRF, or
    other tenant-scoped parent — and is consumed by leaf/spine interface
    policy groups to take effect on physical ports. The minimal call (only
    `name`) produces the safe object: LLDP transmit and receive stay enabled
    (the ACI/provider default posture, needed for neighbor discovery and most
    interoperability tooling), the DCBX version stays at the provider default,
    and the Terraform orchestrator annotation is preserved.

    object({
      name           = string                                     # REQUIRED. Policy name; immutable — a change forces replacement. 1-64 chars.
      receive_state  = optional(string, "enabled")                # LLDP RX admin state. One of: disabled, enabled.
      transmit_state = optional(string, "enabled")                # LLDP TX admin state. One of: disabled, enabled.
      dcbxp_version  = optional(string, "CEE")                    # Data Center Bridging Exchange Protocol version. One of: CEE, IEEE. Changing it may disrupt port parameter negotiation (APIC 6.0(3d)+).
      annotation     = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias     = optional(string, null)                     # Display alias shown in the APIC GUI.
      description    = optional(string, null)                     # Free-form description.
      owner_key      = optional(string, null)                     # Client key for entity correlation.
      owner_tag      = optional(string, null)                     # Client tag (e.g. who/what created the object).
      annotations    = optional(map(string), {})                  # ACI tagAnnotation {key,value} pairs, given as a {key = value} map. Empty manages none.
      tags           = optional(map(string), {})                  # ACI tagTag {key,value} pairs, given as a {key = value} map. Empty manages none.
    })
  EOT

  type = object({
    name           = string
    receive_state  = optional(string, "enabled")
    transmit_state = optional(string, "enabled")
    dcbxp_version  = optional(string, "CEE")
    annotation     = optional(string, "orchestrator:terraform")
    name_alias     = optional(string, null)
    description    = optional(string, null)
    owner_key      = optional(string, null)
    owner_tag      = optional(string, null)
    annotations    = optional(map(string), {})
    tags           = optional(map(string), {})
  })

  validation {
    condition     = length(var.lldp_interface_policy.name) >= 1 && length(var.lldp_interface_policy.name) <= 64
    error_message = "lldp_interface_policy.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.lldp_interface_policy.name))
    error_message = "lldp_interface_policy.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = contains(["disabled", "enabled"], var.lldp_interface_policy.receive_state)
    error_message = "lldp_interface_policy.receive_state must be one of: disabled, enabled."
  }

  validation {
    condition     = contains(["disabled", "enabled"], var.lldp_interface_policy.transmit_state)
    error_message = "lldp_interface_policy.transmit_state must be one of: disabled, enabled."
  }

  validation {
    condition     = contains(["CEE", "IEEE"], var.lldp_interface_policy.dcbxp_version)
    error_message = "lldp_interface_policy.dcbxp_version must be one of: CEE, IEEE."
  }
}
