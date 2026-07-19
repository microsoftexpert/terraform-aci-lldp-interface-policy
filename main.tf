# ── Keystone: the LLDP interface policy ────────────────────────────────────────
# The LLDP interface policy (lldpIfPol) is a fabric access (infra) policy; its id
# is the Distinguished Name (DN) uni/infra/lldpIfP-{name}. It sits directly under
# uni/infra — it has no tenant, VRF, or other tenant-scoped parent — and is
# consumed by leaf/spine interface policy groups to take effect on physical
# ports. `name` is immutable — a change forces a new policy.
resource "aci_lldp_interface_policy" "this" {
  name = var.lldp_interface_policy.name

  receive_state  = var.lldp_interface_policy.receive_state
  transmit_state = var.lldp_interface_policy.transmit_state
  dcbxp_version  = var.lldp_interface_policy.dcbxp_version

  annotation  = var.lldp_interface_policy.annotation
  name_alias  = var.lldp_interface_policy.name_alias
  description = var.lldp_interface_policy.description
  owner_key   = var.lldp_interface_policy.owner_key
  owner_tag   = var.lldp_interface_policy.owner_tag

  # ACI metadata lists (tagAnnotation / tagTag). Accepted as {key = value} maps for
  # ergonomics and converted to the provider's {key, value} object shape. Left
  # unmanaged (null) when empty so the module never fights provider-computed state.
  annotations = length(var.lldp_interface_policy.annotations) > 0 ? [
    for k, v in var.lldp_interface_policy.annotations : { key = k, value = v }
  ] : null
  tags = length(var.lldp_interface_policy.tags) > 0 ? [
    for k, v in var.lldp_interface_policy.tags : { key = k, value = v }
  ] : null
}
