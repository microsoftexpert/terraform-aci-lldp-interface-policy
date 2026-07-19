# SCOPE.md — terraform-aci-lldp-interface-policy

## Design intent

This module manages a single Cisco ACI **LLDP interface policy** (`aci_lldp_interface_policy`, class
`lldpIfPol`, DN `uni/infra/lldpIfP-{name}`) — a fabric access (infra) policy that sets the per-port LLDP
transmit/receive administrative state and DCBX protocol version. It is a reusable, named policy object with
no configuration of its own beyond identity and metadata; its purpose is to be referenced by leaf/spine
interface policy groups so a set of physical ports adopts a consistent LLDP posture. This module keeps that
policy small, identifiable (the `orchestrator:terraform` annotation is preserved), and secure by default,
and emits the policy DN that policy-group modules consume as their LLDP relation.

## In scope

- `aci_lldp_interface_policy.this` — the LLDP interface policy (single keystone). Includes the metadata tail
  (`annotation`, `name_alias`, `description`, `owner_key`, `owner_tag`) and the `annotations` / `tags`
  key-value lists.

## Out of scope / consumed by DN

- The leaf/spine interface policy groups that bind ports to this policy (`terraform-aci-leaf-access-port-policy-group`,
  `terraform-aci-leaf-access-bundle-policy-group`, `terraform-aci-spine-access-port-policy-group`) are owned by
  their own modules and consume this policy's `id` (DN) as their LLDP relation target.
- The `uni/infra` container itself is a fixed fabric singleton — it is not created by any module and is not
  a variable here.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `lldp_interface_policy` | `object({ name, receive_state, transmit_state, dcbxp_version, annotation, name_alias, description, owner_key, owner_tag, annotations, tags })` | caller |

The LLDP interface policy is a fabric access (infra) object addressed directly under `uni/infra` — it takes
**no** parent DN, and it never takes credentials or the APIC URL (those are provider/caller configuration).

## 🔑 Required APIC Roles & Privileges

- **Create / modify / delete an LLDP interface policy:** a custom role with **infra** (Fabric Access Policy)
  **write** privilege, scoped to the **`all`** security domain. Fabric access policies under `uni/infra`
  govern interface behavior fabric-wide and are not tenant-scoped, so the writing role must carry the
  `all`-domain infra privilege rather than a tenant-scoped role.
- **Referenced by interface policy groups:** **read** on this policy for any role authoring leaf/spine
  interface policy groups that bind to it.

## Cisco ACI Prerequisites

- A reachable APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, configured and
  authenticated by the caller (never in this module).
- In production, the provider set with `insecure = false` and proper CA trust (the provider default
  `insecure = true` is not a safe steady state).
- `uni/infra` always exists as a fixed fabric container — no separate parent object needs to be created
  first.
- If `dcbxp_version = "IEEE"` is required, the target APIC must run 6.0(3d) or later.
- A leaf/spine interface policy group (owned elsewhere) must reference this policy's DN for it to take
  effect on any physical port.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | LLDP interface policy DN (`uni/infra/lldpIfP-{name}`) | leaf-access-port-policy-group, leaf-access-bundle-policy-group, spine-access-port-policy-group — any module wiring an LLDP relation onto a physical interface |
| `name` | Policy name | composition / audit |
| `receive_state` | Applied LLDP RX administrative state | audit / troubleshooting |
| `transmit_state` | Applied LLDP TX administrative state | audit / troubleshooting |

## Provider gotchas

- `name` is immutable (force-new) — a change replaces the policy, and any policy-group relation pointing at
  it must be re-linked.
- The provider still exposes legacy `admin_rx_st` / `admin_tx_st` attributes alongside the current
  `receive_state` / `transmit_state`. They are mutually exclusive with their replacements — the live schema
  rejects a configuration that sets both `receive_state` and `admin_rx_st` (or `transmit_state` and
  `admin_tx_st`) on the same resource — and the legacy pair is flagged deprecated in favor of the current
  one. This module manages only `receive_state` / `transmit_state`.
- `dcbxp_version` changes can disrupt in-flight DCBX port-parameter negotiation; treat it as a
  maintenance-window change on production interfaces (APIC 6.0(3d)+ for `IEEE`).
- `annotation` (singular, the orchestrator marker) and `annotations` (plural, the tagAnnotation list) are
  distinct fields — both are managed here.
- This is a fabric-scoped (infra) access policy — no `validate_relation_dn` concern on this resource itself,
  since it takes no parent DN or typed relation; downstream policy-group modules that reference this
  policy's DN are subject to that validation instead.
- Password authentication is subject to APIC login-rate thresholds; signature-based (X.509) auth is
  preferred for automation.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is
  `aci_lldp_interface_policy.this` and the policy `id` (its DN) is emitted first for cross-module wiring.
- Per this suite's secure-by-default convention, the minimal call keeps LLDP transmit and receive enabled
  (the interoperable, discoverable posture most fabrics want), leaves `dcbxp_version` at its provider
  default, and manages no user metadata — nothing permissive or disruptive by omission.
- Per this suite's type-is-the-contract convention, `annotations` / `tags` are accepted as `{key = value}`
  maps (unique keys by construction) and converted to the provider's list shape, and `name` is
  length/character validated at plan time; `receive_state`, `transmit_state`, and `dcbxp_version` are
  validated against their live-schema enum values.
- Per this suite's scope convention, the policy takes no parent DN (it is addressed directly under the
  fixed `uni/infra` container) and no provider configuration — scope is the object's own DN, and
  authentication is the caller's concern.
- Per this suite's non-deprecated-attribute convention, the module wires the current `receive_state` /
  `transmit_state` attributes and never the deprecated `admin_rx_st` / `admin_tx_st` pair.
