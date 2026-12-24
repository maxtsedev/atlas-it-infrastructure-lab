# ADR-001 · One AD domain across offices

**Accepted for the isolated lab · 2026-12-17 · ATLAS lab owner · [AD-01](../REQUIREMENTS.md)**  
Deployed on SYD-DC01 on 2026-12-18. The DC A and LDAP SRV records passed local DNS checks. Client A and LDAP SRV lookups passed on retest. See [AD-02](../tests/verification.md).

## Decision

Use `ad.atlas.test` as the shared Active Directory DNS domain. Name domain controllers with a site code, the role DC and a two-digit sequence within that site. For example, `SYD-DC01` identifies Sydney’s first domain controller.

| Site | Hostname | Fully qualified domain name | Scope |
| --- | --- | --- | --- |
| Sydney | `SYD-DC01` | `syd-dc01.ad.atlas.test` | First planned VM |
| Melbourne | `MEL-DC01` | `mel-dc01.ad.atlas.test` | Naming example if the branch needs a local controller |
| Brisbane | `BNE-DC01` | `bne-dc01.ad.atlas.test` | Future expansion example |

## Why this option

Sydney and Melbourne share a directory. A third office could open later. An operator reading a ticket should be able to identify a controller’s intended location and role without looking up a list of server numbers.

| Option | Benefit | Trade-off |
| --- | --- | --- |
| A · `dc01.syd.atlas.test` | Short hostnames and a clear reference to the original office | The shared suffix would still say Sydney for Melbourne hosts. The operator would need another way to tell sites apart. |
| B · `syd-dc01.ad.atlas.test` | Each controller identifies its site. Adding an office leaves the domain unchanged. | Site codes need consistent allocation. A permanent relocation can make a hostname misleading. |

Both options can serve multiple offices. The deciding factor was what staff could infer from the name during support work. Evaluate each branch’s connectivity and service requirements before deploying a local controller.

## Validation and review

1. Before deployment, check that all planned hostnames are unique and that appending the shared domain produces the FQDNs above. Reject a duplicate hostname or a different suffix.
2. After deployment, use the Windows lab client to resolve `syd-dc01.ad.atlas.test` through lab DNS. Compare the answer with the assigned server IP. Check that an unused test name has no address record.
3. If a check fails, pause the domain join, compare the client DNS settings, server name and zone records with the plan, correct the discrepancy and repeat the check.

Review the naming scheme before relocating a controller or using a registered namespace. The lab uses [the reserved .test suffix](https://www.rfc-editor.org/rfc/rfc2606.html). For a production rollout, select an organisation-controlled registered suffix following [Microsoft’s forest root guidance](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/selecting-the-forest-root-domain).
