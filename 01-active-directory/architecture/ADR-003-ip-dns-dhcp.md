# ADR-003 · Addressing, DNS and DHCP for the Sydney lab

**Accepted design · 2026-12-17 · ATLAS lab owner · AD-02**  
Verified on 2026-12-18. SYD-DC01 hosts AD DNS and the authorized DHCP scope at 10.77.10.10/24. SYD-PC007 obtained 10.77.10.100/24 from that server, received its DNS settings with no IPv4 gateway, and resolved the DC A and LDAP SRV records.

## Decision

Use one isolated IPv4 subnet, `10.77.10.0/24` (mask `255.255.255.0`), for the initial lab. Reserve `10.77.10.1` for a future router. Leave the default gateway unset on both VMs and omit the DHCP router option until a router exists.

| Host | Address assignment | DNS server | Role and scope |
| --- | --- | --- | --- |
| SYD-DC01 | Static `10.77.10.10` | `10.77.10.10` | Initial domain controller, DNS and DHCP |
| SYD-PC007 | DHCP `10.77.10.100–10.77.10.199` | `10.77.10.10` via DHCP | Initial Windows 11 client |
| SYD-FS01 | Planned static `10.77.10.11` | `10.77.10.10` | Future file server. Address set aside in the plan only |

The pool holds 100 leases. The lab models 50 employee identities using one reusable client. Revisit capacity by device count before adding sites or VLANs.

## Rationale and trade-offs

- Keep infrastructure addresses outside the pool. A manually configured `10.77.10.110` would remain eligible for a DHCP lease in this design. Using `.10` avoids that collision without a separate exclusion.
- DHCP keeps client settings consistent. Its scope should provide the subnet mask, DNS server `10.77.10.10` (option 006) and domain suffix `ad.atlas.test` (option 015). SYD-DC01 is the only intended DHCP server on this segment.
- The first and only DNS-hosting controller uses its own address. Clients need the internal records for [domain controller discovery](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/verify-srv-dns-records-have-been-created). Public DNS cannot supply this private zone. Follow [Microsoft’s DNS client guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/best-practices-for-dns-client-settings).
- Combining roles saves memory but creates a single point of failure. Revisit DNS and DHCP availability before branch deployment.

## Planned checks

1. Before enabling DHCP, verify both VM adapters are on the same private segment. Confirm that no bridge, second adapter or other DHCP service connects to it. Stop if isolation is uncertain.
2. On SYD-PC007, inspect `ipconfig /all`. Check the lease range, DHCP server, DNS server, mask and absence of a gateway on the lab adapter. The first lease need not be `.100`.
3. Use the client's configured resolver to query `nslookup -type=SRV _ldap._tcp.dc._msdcs.ad.atlas.test`. Expect `syd-dc01.ad.atlas.test`. Resolve that name and expect `10.77.10.10`. An unused hostname in the zone should have no address record.
4. Join the domain, restart, sign in and record the evidence. If a lease comes from an unexpected server, disconnect the lab adapters, review network assignment and fix the isolation issue before retrying.

[Device naming](ADR-002-device-naming.md) · [Verification log](../tests/verification.md)
