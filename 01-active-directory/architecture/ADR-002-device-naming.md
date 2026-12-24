# ADR-002 · Server and desktop naming

**Accepted for the lab · 2026-12-17 · ATLAS lab owner · AD-01 and SD-01**

## Decision

Keep the site and server role in each server name. For a fixed desktop, use the site, device type and stable asset number. Maintain the current department and assigned user in GLPI. A handover within the same office leaves the hostname unchanged.

| Device | Hostname | FQDN | Planned use |
| --- | --- | --- | --- |
| Sydney domain controller | `SYD-DC01` | `syd-dc01.ad.atlas.test` | Initial lab |
| Sydney desktop, asset 007 | `SYD-PC007` | `syd-pc007.ad.atlas.test` | Reusable Windows 11 client |
| Sydney file server | `SYD-FS01` | `syd-fs01.ad.atlas.test` | Future dedicated file service |

Server numbers identify the instance of a role at a site. The digits in a desktop name identify its asset. Preserve the leading zeros when recording asset `007`.

## Trade-off

`SYD-SALES-007` would tell the service desk which team first used the device. After a transfer to Finance, the name would be misleading unless the team renamed the computer. With `SYD-PC007`, a technician needs to look up the assignment in GLPI. The same hostname can appear throughout the device's ticket history.

## Planned handover check

1. Find asset 007 by hostname and record its initial Sales assignment, user and linked ticket.
2. Reassign the existing asset to Finance and its new user. Record the effective date and the handover ticket. Keep the prior assignment in the history.
3. Look up the asset by both hostname and asset number. Verify that both searches identify the same record, the old user is no longer current and previous tickets remain linked. Check another device for unintended changes.
4. If the assignment is wrong, correct the existing record against the approved handover and repeat the checks. Verify access rights separately in AD.

Review the site code if a device moves permanently to another office. Revisit the convention before applying it to roaming laptops.

**Status** Design only. No host or GLPI record has been created.

[Domain decision](ADR-001-domain-naming.md) · [Directory requirements](../REQUIREMENTS.md) · [Service desk requirements](../../03-service-desk/REQUIREMENTS.md)
