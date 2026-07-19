# 💙 Cisco ACI **LLDP Interface Policy** Terraform Module

> Manage a Cisco ACI **LLDP interface policy** — a fabric access (infra) policy (class `lldpIfPol`, DN `uni/infra/lldpIfP-{name}`) that sets per-port LLDP transmit/receive state and DCBX version — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI LLDP interface policy and its metadata tail as one coherent,
secure-by-default unit:

- 🔎 **The LLDP interface policy** (`aci_lldp_interface_policy.this`) — a fabric access (infra) policy in the ACI Management Information Tree (MIT), addressed by the Distinguished Name `uni/infra/lldpIfP-{name}`, directly under `uni/infra`.
- 📡 **LLDP transmit/receive administrative state** — `transmit_state` and `receive_state`, each defaulting to `enabled` so neighbor discovery and interoperability tooling keep working out of the box.
- 🔀 **DCBX protocol version** — `dcbxp_version`, defaulting to the provider's `CEE` posture (`IEEE` requires APIC 6.0(3d)+ and is opt-in).
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed objects are identifiable in APIC), `name_alias`, and `description`, plus `owner_key` / `owner_tag` and the `annotations` / `tags` key-value lists.
- 🔑 **Scope, not credentials** — the policy is a fabric-root (infra) object with no tenant/VRF parent; authentication and the APIC URL are the caller's provider concern and are never module variables.

> 💡 **Why it matters:** LLDP interface policies are one of the small, reusable building blocks that leaf and spine interface policy groups compose together to define a port's behavior. A consistent, identifiable LLDP posture — applied the same way across every policy group that references it — keeps neighbor-discovery behavior predictable fabric-wide instead of drifting port by port.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  lldp["terraform-aci-lldp-interface-policy (this module)"]:::this
  cls["aci_lldp_interface_policy - class lldpIfPol - DN uni/infra/lldpIfP-{name}"]:::keystone
  cdp["terraform-aci-cdp-interface-policy"]:::sib
  llp["terraform-aci-link-level-interface-policy"]:::sib
  papg["terraform-aci-leaf-access-port-policy-group"]:::sib
  bapg["terraform-aci-leaf-access-bundle-policy-group"]:::sib
  sapg["terraform-aci-spine-access-port-policy-group"]:::sib

  apic -->|"provider configured by caller"| lldp
  lldp -->|"manages"| cls
  cls -->|"lldp_if_pol_dn"| papg
  cls -->|"lldp_if_pol_dn"| bapg
  cls -->|"lldp_if_pol_dn"| sapg
  cdp -->|"sibling policy, same policy group"| papg
  llp -->|"sibling policy, same policy group"| papg

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The LLDP interface policy is a standalone fabric access (infra) object. It takes no parent DN and emits an
`id` (its DN, `uni/infra/lldpIfP-{name}`) that leaf and spine interface policy groups consume as their LLDP
relation, alongside sibling interface policies such as CDP and link-level.

## 🧬 What this module builds

```mermaid
graph TD
  n["lldp_interface_policy.name (required, immutable)"]:::in
  st["receive_state / transmit_state (enabled by default)"]:::in
  dcbx["dcbxp_version (CEE by default)"]:::in
  meta["annotation / name_alias / description / owner_key / owner_tag"]:::in
  at["annotations / tags (key/value maps)"]:::in
  this["aci_lldp_interface_policy.this (keystone, lldpIfPol)"]:::this
  oid["output: id (DN uni/infra/lldpIfP-{name})"]:::out
  onm["output: name"]:::out
  orx["output: receive_state"]:::out
  otx["output: transmit_state"]:::out

  n --> this
  st --> this
  dcbx --> this
  meta --> this
  at --> this
  this --> oid
  this --> onm
  this --> orx
  this --> otx

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_lldp_interface_policy` | `this` | 1 (keystone) | The LLDP interface policy / fabric access (infra) policy (`lldpIfPol`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the policy is a fabric access (infra) object addressed directly under the fixed `uni/infra` container (no parent DN). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`lldp_interface_policy.name` is immutable.** Changing it forces replacement — a new policy DN, and any policy-group relation pointing at the old one must be re-linked.
- ⚠️ **Legacy `admin_rx_st` / `admin_tx_st` attributes are deprecated and mutually exclusive with their replacements.** The live schema rejects a configuration that sets `admin_rx_st` alongside `receive_state` (or `admin_tx_st` alongside `transmit_state`) on the same resource, and flags the legacy pair for removal in a future major version. This module manages only the current `receive_state` / `transmit_state` attributes.
- ℹ️ **`receive_state` / `transmit_state` accept exactly `"disabled"` or `"enabled"`**, each defaulting to `"enabled"`. `dcbxp_version` accepts exactly `"CEE"` or `"IEEE"` (default `"CEE"`); `"IEEE"` requires APIC 6.0(3d) or later and can affect in-flight port-parameter negotiation when changed.
- ℹ️ **`annotations` and `tags` are typed `{ key, value }` lists** on this resource. This module accepts them as ergonomic `{ key = value }` maps and converts them, leaving the attribute `null` (unmanaged) when empty.
- ⚠️ **`annotation` (singular) and `annotations` (plural) are different fields.** `annotation` is the single orchestrator marker (defaults to `orchestrator:terraform`); `annotations` is the separate user-defined tagAnnotation list. This module manages both.
- ℹ️ **`id` is the DN** (`uni/infra/lldpIfP-{name}`), computed by APIC at create. It is the value downstream interface-policy-group modules consume as their LLDP relation target.
- ℹ️ **No parent DN input.** Unlike tenant-scoped modules, this policy has no `tenant_dn`/`application_profile_dn`-style variable — it composes directly under the fixed, always-present `uni/infra` fabric container.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / modify / delete an LLDP interface policy:** a custom role with **infra** (Fabric Access Policy) **write** privilege, scoped to the **`all`** security domain. Fabric access policies under `uni/infra` govern interface behavior fabric-wide and are not tenant-scoped, so the writing role must carry the `all`-domain infra privilege rather than a tenant-scoped role.
- **Referenced by policy groups:** **read** on this policy for any role authoring leaf/spine interface policy groups that bind to it.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- `uni/infra` always exists as a fixed fabric container — no separate parent object needs to be created first.
- If you set `dcbxp_version = "IEEE"`, the target APIC must run 6.0(3d) or later.
- A leaf/spine interface policy group (owned by its own module) must reference this policy's DN for it to take effect on any physical port.

## 📁 Module Structure

```
terraform-aci-lldp-interface-policy/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the lldp_interface_policy object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_lldp_interface_policy.this (keystone) + metadata tail
├── outputs.tf       # id (the DN) first, then name / receive_state / transmit_state
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name        = "lldp-enabled"
    description = "Standard LLDP posture for access ports"
  }
}

output "lldp_if_pol_dn" {
  value = module.lldp_if_pol.id # pass this to a leaf/spine interface policy group's LLDP relation
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `lldp_interface_policy` | `object({...})` | caller (policy name + LLDP/DCBX settings + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | LLDP interface policy DN (`uni/infra/lldpIfP-{name}`) — primary reference | leaf-access-port-policy-group, leaf-access-bundle-policy-group, spine-access-port-policy-group — any module wiring an LLDP relation onto a physical interface |
| `name` | Policy name | composition / audit |
| `receive_state` | Applied LLDP RX administrative state | audit / troubleshooting |
| `transmit_state` | Applied LLDP TX administrative state | audit / troubleshooting |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a policy with secure defaults</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name = "lldp-enabled"
  }
}
```

> 💡 The minimal call creates only the policy, with LLDP transmit and receive both `enabled` and `dcbxp_version` at the provider default `CEE`. `annotation` is preserved as `orchestrator:terraform`, so the object is identifiable as Terraform-managed in APIC.
</details>

<details><summary><strong>2 · Description and GUI alias</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name        = "lldp-enabled"
    name_alias  = "LLDP Enabled"
    description = "Standard LLDP posture for host-facing access ports"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded in the DN.
</details>

<details><summary><strong>3 · Explicit LLDP transmit/receive state</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name           = "lldp-enabled"
    receive_state  = "enabled"
    transmit_state = "enabled"
  }
}
```

> ℹ️ Stated explicitly here for clarity — this matches the module's own secure default, so the minimal call in Example 1 behaves identically.
</details>

<details><summary><strong>4 · Disabling LLDP on a hardened interface class</strong></summary>

```hcl
module "lldp_if_pol_disabled" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name           = "lldp-disabled"
    receive_state  = "disabled"
    transmit_state = "disabled"
    description    = "LLDP suppressed on ports facing an untrusted or third-party device"
  }
}
```

> 🔒 Disabling LLDP is a deliberate hardening choice for ports where neighbor-discovery information should not be advertised or accepted (e.g. facing an untrusted third-party device). It is opt-in — the module default keeps LLDP enabled.
</details>

<details><summary><strong>5 · IEEE DCBX version (requires APIC 6.0(3d)+)</strong></summary>

```hcl
module "lldp_if_pol_ieee" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name          = "lldp-dcbx-ieee"
    dcbxp_version = "IEEE"
  }
}
```

> ⚠️ Changing `dcbxp_version` can disrupt in-flight DCBX port-parameter negotiation on already-connected devices. Confirm the target APIC runs 6.0(3d) or later, and treat the change as a maintenance-window activity on production interfaces.
</details>

<details><summary><strong>6 · A custom annotation marker</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name       = "lldp-enabled"
    annotation = "orchestrator:terraform:platform-team"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that marker.
</details>

<details><summary><strong>7 · User metadata via the annotations (tagAnnotation) list</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name = "lldp-enabled"
    annotations = {
      "cost-center" = "CC-4021"
      "environment" = "production"
      "owner"       = "network-platform"
    }
  }
}
```

> ℹ️ `annotations` is given as an ergonomic `{ key = value }` map and rendered as the ACI `tagAnnotation` `{key, value}` list. Keys are unique by construction.
</details>

<details><summary><strong>8 · Classification tags (tagTag) list</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name = "lldp-enabled"
    tags = {
      "tier" = "access"
    }
  }
}
```

> ℹ️ `tags` maps to the ACI `tagTag` list — use it for classification/labeling distinct from the free-form `annotations`.
</details>

<details><summary><strong>9 · Ownership and correlation keys</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name      = "lldp-enabled"
    owner_key = "cmdb-9931"
    owner_tag = "provisioned-by-network-automation"
  }
}
```

> ℹ️ `owner_key` and `owner_tag` let external systems correlate this object with their own records — neither carries security posture.
</details>

<details><summary><strong>10 · A fully-annotated policy (all metadata)</strong></summary>

```hcl
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name           = "lldp-enabled"
    name_alias     = "LLDP Enabled"
    description    = "Standard LLDP posture for host-facing access ports"
    receive_state  = "enabled"
    transmit_state = "enabled"
    dcbxp_version  = "CEE"
    owner_key      = "cmdb-9931"
    owner_tag      = "network-automation"
    annotations    = { "cost-center" = "CC-4021", "environment" = "production" }
    tags           = { "tier" = "access" }
  }
}
```

</details>

<details><summary><strong>11 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy
# management only — not a fabric-wide admin — for day-2 changes to
# interface policies.
provider "aci" {
  # username    = "svc-infra-admin"    # a custom role with infra write
  #                                     # privilege, scoped to the all domain
  # private_key = var.apic_private_key  # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "lldp_if_pol" {
  source                 = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"
  lldp_interface_policy   = { name = "lldp-enabled" }
}
```

> 🔒 Fabric access policies affect the whole fabric, not a single tenant — scope the writing role to a custom role with infra write privilege in the `all` security domain rather than a broad `admin` login. Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>12 · Many policies from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  lldp_policies = {
    "lldp-enabled"  = { name = "lldp-enabled" }
    "lldp-disabled" = { name = "lldp-disabled", receive_state = "disabled", transmit_state = "disabled" }
    "lldp-dcbx-ieee" = { name = "lldp-dcbx-ieee", dcbxp_version = "IEEE" }
  }
}

module "lldp_if_pols" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"
  for_each = local.lldp_policies

  lldp_interface_policy = each.value
}

output "lldp_if_pol_dns" {
  value = { for k, m in module.lldp_if_pols : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a small library of reusable LLDP postures from a single, auditable map.
</details>

<details><summary><strong>13 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "lldp_if_pol" {
  source                = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"
  lldp_interface_policy  = { name = "lldp-enabled" }
}

output "lldp_if_pol_dn"            { value = module.lldp_if_pol.id }             # uni/infra/lldpIfP-lldp-enabled
output "lldp_if_pol_name"          { value = module.lldp_if_pol.name }
output "lldp_if_pol_receive_state" { value = module.lldp_if_pol.receive_state }
```

</details>

<details><summary><strong>14 · Wiring the LLDP policy DN into a leaf access port policy group</strong></summary>

```hcl
module "lldp_if_pol" {
  source                = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"
  lldp_interface_policy  = { name = "lldp-enabled" }
}

module "leaf_port_pg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name             = "access-hosts-pg"
    lldp_if_pol_dn   = module.lldp_if_pol.id # <-- the LLDP policy's DN becomes the policy group's relation
  }
}
```

</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — LLDP + CDP interface policies → leaf access port policy group → leaf interface profile → leaf switch profile</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) An LLDP interface policy — this module.
module "lldp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"

  lldp_interface_policy = {
    name        = "lldp-enabled"
    description = "Standard LLDP posture for access ports"
  }
}

# 2) A sibling CDP interface policy (from its own module).
module "cdp_if_pol" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name = "cdp-enabled"
  }
}

# 3) A leaf access port policy group binding both interface policies together.
module "leaf_port_pg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name           = "access-hosts-pg"
    lldp_if_pol_dn = module.lldp_if_pol.id
    cdp_if_pol_dn  = module.cdp_if_pol.id
  }
}

# 4) A leaf interface profile selecting the ports that use the policy group.
module "leaf_intf_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-interface-profile.git?ref=v1.0.0"

  leaf_interface_profile = {
    name = "access-hosts-intf-profile"
  }
  port_selectors = {
    "eth1-1-to-1-48" = {
      from_port      = "1"
      to_port        = "48"
      policy_group_dn = module.leaf_port_pg.id
    }
  }
}

# 5) A leaf switch profile applying the interface profile to specific leaf nodes.
module "leaf_switch_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-switch-profile.git?ref=v1.0.0"

  leaf_switch_profile = {
    name = "leaf-101-102"
  }
  interface_profile_dns = [module.leaf_intf_profile.id]
  node_ids               = ["101", "102"]
}

output "lldp_if_pol_dn" { value = module.lldp_if_pol.id }
```

> 🏗️ One reusable LLDP posture in; a fully-scoped leaf access-port configuration out. The LLDP interface policy composes alongside its CDP sibling into a policy group, which an interface profile applies to specific ports, which a switch profile applies to specific leaf nodes — the standard ACI access-policy composition chain.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `lldp_interface_policy` | `object({...})` | ✅ | — | The policy: `name` (required, immutable) plus LLDP/DCBX settings and the metadata tail. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "lldp_interface_policy" {
  type = object({
    name           = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    receive_state  = optional(string, "enabled")                # disabled | enabled
    transmit_state = optional(string, "enabled")                # disabled | enabled
    dcbxp_version  = optional(string, "CEE")                    # CEE | IEEE (IEEE requires APIC 6.0(3d)+)
    annotation     = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
    name_alias     = optional(string, null)                     # GUI display alias
    description    = optional(string, null)                     # free-form description
    owner_key      = optional(string, null)                     # client correlation key
    owner_tag      = optional(string, null)                     # client correlation tag
    annotations    = optional(map(string), {})                  # tagAnnotation {key,value} pairs as a {key = value} map
    tags           = optional(map(string), {})                  # tagTag {key,value} pairs as a {key = value} map
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules);
  # receive_state/transmit_state in [disabled, enabled]; dcbxp_version in [CEE, IEEE]
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | LLDP interface policy Distinguished Name (`uni/infra/lldpIfP-{name}`) | Primary cross-module reference — pass to a policy group's LLDP relation. |
| `name` | Policy name | For composition / audit. |
| `receive_state` | Applied LLDP RX administrative state | For audit / troubleshooting. |
| `transmit_state` | Applied LLDP TX administrative state | For audit / troubleshooting. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_lldp_interface_policy.this` is the single resource. The policy is a reusable, named object — the interface policy groups that bind it to ports are owned by their own modules and reference this policy by DN, keeping each module small and composable along the MIT.
- **No parent DN.** Unlike tenant-scoped modules, this policy composes directly under the fixed `uni/infra` fabric container rather than a caller-supplied parent DN — there is no `tenant_dn`-equivalent variable to wire.
- **Current, non-deprecated attributes only.** The live provider schema still carries legacy `admin_rx_st` / `admin_tx_st` attributes, but they are mutually exclusive with `receive_state` / `transmit_state` and flagged deprecated. This module wires only the current pair.
- **Unmanaged when empty.** When `annotations` / `tags` are empty the module passes `null` rather than an empty list, so it never fights provider-computed state or produces a spurious diff.
- **Immutable identity.** `lldp_interface_policy.name` is force-new: a rename destroys and recreates the policy, and any policy group referencing the old DN must be re-linked. The two `validation` blocks reject names that violate the ACI length/character rules at plan time, not apply time.
- **Secure by omission.** The minimal call keeps LLDP transmit and receive enabled (the interoperable default most fabrics want), leaves the DCBX version at its provider default, and sets no disruptive posture.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `lldp_interface_policy.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `receive_state` / `transmit_state` | `enabled` — LLDP neighbor discovery and interoperability tooling keep working | Set to `disabled` deliberately for hardened/untrusted-facing ports. |
| `dcbxp_version` | `CEE` — the provider's conservative default | Set `IEEE` only on APIC 6.0(3d)+ and in a maintenance window (renegotiation impact). |
| `annotations` / `tags` | `{}` — no user metadata managed, no spurious diffs | Populate the maps explicitly. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the policy carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `lldp_interface_policy` object type, runs the `name`/`receive_state`/`transmit_state`/`dcbxp_version` validations, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): APIC-side name-collision checks, DCBX renegotiation behavior on live ports, and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
id             = "uni/infra/lldpIfP-lldp-enabled"
name           = "lldp-enabled"
receive_state  = "enabled"
transmit_state = "enabled"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `lldp_interface_policy.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `lldp_interface_policy.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `lldp_interface_policy.receive_state must be one of: disabled, enabled` | Typo or unsupported value passed | Use exactly `"disabled"` or `"enabled"`. |
| `lldp_interface_policy.dcbxp_version must be one of: CEE, IEEE` | Typo or unsupported value passed | Use exactly `"CEE"` or `"IEEE"`; confirm APIC 6.0(3d)+ for `IEEE`. |
| Changing `name` wants to destroy/recreate the policy | `lldp_interface_policy.name` is immutable (force-new) | Treat a rename as a migration; re-link any policy group referencing the old DN. |
| Provider error citing `admin_rx_st` / `admin_tx_st` conflicts | Both a legacy and current attribute were set together | Set only `receive_state` / `transmit_state` — this module never sets the deprecated pair. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_lldp_interface_policy`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/lldp_interface_policy)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `lldpIfPol` (the LLDP interface policy).
- Sibling modules: `terraform-aci-cdp-interface-policy`, `terraform-aci-link-level-interface-policy`, `terraform-aci-leaf-access-port-policy-group`, `terraform-aci-leaf-access-bundle-policy-group`, `terraform-aci-spine-access-port-policy-group`, `terraform-aci-leaf-interface-profile`, `terraform-aci-leaf-switch-profile`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
