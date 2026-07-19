output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the LLDP interface policy —
    uni/infra/lldpIfP-{name}. This is the primary cross-module reference: pass
    it to a leaf/spine interface policy group module's LLDP relation (e.g.
    `relation_to_lldp_if_pol`) so a physical port picks up this policy.
  EOT
  value       = aci_lldp_interface_policy.this.id
}

output "name" {
  description = "The LLDP interface policy name (lldpIfPol.name)."
  value       = aci_lldp_interface_policy.this.name
}

output "receive_state" {
  description = "The LLDP RX administrative state applied (lldpIfPol.adminRxSt / receive_state)."
  value       = aci_lldp_interface_policy.this.receive_state
}

output "transmit_state" {
  description = "The LLDP TX administrative state applied (lldpIfPol.adminTxSt / transmit_state)."
  value       = aci_lldp_interface_policy.this.transmit_state
}
