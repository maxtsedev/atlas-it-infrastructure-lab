# CHG-NET-01 | Simulated change and recovery

**Status:** Rollback and replacement-device recovery passed in Cisco Packet Tracer 9.2.0; fleet-wide actual configuration exports and separate VLAN inventory complete; independent review pending. AI-assisted lab exercise, 26 December 2026 (UTC+11).

## Change record

| Field | Record |
|---|---|
| Request and approval | Lab owner explicitly requested NET-06 implementation; simulated approval for isolated exercise only |
| Owner | Lab operator (AI-assisted); no independent reviewer sign-off |
| Window | 26 December 2026, isolated simulator session; exact duration not measured |
| Purpose | Test impact and rollback of removing Guest VLAN 20 from branch uplink |
| Risk | Guest DHCP and external connectivity interrupted; Staff should remain unaffected |
| Scope | B1 Gi0/1 in 11-change-rollback.pkt only; no live network or other project |
| Trigger | Lost Guest connectivity or DHCP renewal, or any unexpected Staff regression |
| Result | Trigger met; rollback succeeded; no permanent intended change |

## Pre-change backup and baseline

The recovered 10-routing-recovered.pkt was copied to CHG-NET-01-baseline.pkt (identical SHA-256). B1 running and startup configurations were separately exported through the simulator and were byte-identical. The VLAN database was captured separately: 1 default, 10 Staff, 20 Guest, 40 Management, 999 PARKING and defaults 1002–1005. The text export omits VLAN definitions; a topology copy preserves the wider simulator state. The other six devices' individual text exports were not made before the change; candidate templates are not backups.

## Execution and rollback

On B1, from privileged EXEC:

```text
configure terminal
interface gigabitEthernet0/1
switchport trunk allowed vlan 10,40
end
show interfaces trunk
```

| Probe | Before | During | After rollback |
|---|---|---|---|
| B1 Gi0/1 allowed and active VLANs | 10,20,40 | 10,40 | 10,20,40 |
| LAP-V Guest outside IP 203.0.113.10 | 4/4 | 0/4 | 4/4 |
| LAP-V DHCP | 10.84.32.142/27 | Release then renew failed | 10.84.32.142/27, gateway .129, DNS 203.0.113.10 |
| PC3 Staff to 10.84.17.66 | Prior recovered 4/4 | 4/4 | 4/4 |
| LAP-V to internal 10.84.17.66 | Policy baseline deny | Not repeated | 0/4 expected deny |

The rollback trigger was met; restored the explicit allowed list:

```text
configure terminal
interface gigabitEthernet0/1
switchport trunk allowed vlan 10,20,40
end
show interfaces trunk
write memory
```

Initially VLANs 20 and 40 were forwarding; after advancing simulated time all three were forwarding. Saved 11-change-rollback.pkt after validation.

## Replacement-device recovery

1. Save a separate copy, 12-device-recovery.pkt. Remove B1 only in that copy, add a blank 2960-24TT, reconnect Gi0/1 to MEL-R1 Gi0/0 and Fa0/1–4 respectively to PC3, AP-M, AP-V and PC4.
2. Confirm the fresh VLAN database has only default VLANs. Re-create 10 Staff, 20 Guest, 40 Management, 999 PARKING using the VLAN database UI.
3. Use Config > Global Settings > Running Config > Merge to select the actual B1-running.txt export. The simulator reported "Configuration merged successfully". Restore display name B1; IOS hostname was restored by the merge. Verify and write memory (OK).
4. Compare the actual post-restore running export with the pre-change export: both 3,179 bytes, byte-identical SHA-256. Verify the separately restored VLAN database and trunk.
5. Validate flows and routes. If a client falls back to APIPA during replacement, renew its DHCP lease before concluding that routing is broken. Save the recovered topology. Reopened the saved topology and repeated the key permitted and denied probes.

| Check | Observed |
|---|---|
| B1 show vlan brief | VLAN 10 Fa0/1–2, 20 Fa0/3, 40 Fa0/4, 999 unused Fa0/5–24 and Gi0/2 |
| B1 show interfaces trunk | Gi0/1 802.1Q trunking; allowed, active and forwarding 10,20,40 |
| B1 show ip interface brief | VLAN40 10.84.32.162 up/up; Fa0/1–4 and Gi0/1 up/up; unused interfaces shut |
| MEL-R1 show ip route | 12 subnets, 7 masks; connected branch /25, /27, /28; OSPF 10.84.17.64/27 and other HQ routes via 10.84.0.1; O*E2 default via same next hop; no fault /32 |
| PC3 Staff | Initial SRV 0/4, gateway 0/4; APIPA 169.254.29.221/16, gateway 0.0.0.0. DHCP renew recovered 10.84.32.18/25, GW 10.84.32.1, DNS 10.84.17.66; SRV then 4/4 |
| LAP-V Guest to outside | 3/4 initially, 4/4 repeat |
| LAP-V Guest to internal SRV | 0/4; gateway unreachable messages (expected deny) |
| PC4 management to B1 SVI | 3/4 initially, 4/4 repeat |
| Configuration comparison | Pre-change running/startup and recovered running exports identical SHA-256 |

Transient first misses were observed; ARP or convergence was not separately instrumented. The replacement restored the tested service and security paths. A full fleet export, wider regression and reviewer sign-off remain outstanding; no physical equipment or production recovery is claimed.

## Reopen validation

The saved 12-device-recovery.pkt was reopened successfully. After advancing simulator time, two initial PC3-to-Server0 simple PDUs failed. PC3 ipconfig then confirmed the retained 10.84.32.18/25 lease and gateway 10.84.32.1; CLI ping to the internal Server passed 4/4 without further configuration or lease changes. Guest outside ping was 3/4 initially and 4/4 on repeat; Guest internal ping was 0/4 with gateway unreachable messages. PC4-to-B1 management simple PDU failed initially and succeeded on repeat. These are observed transient failures, not proven convergence timing. The saved file is demonstrable after allowing simulator initialization.

[Shared recovery record](../../templates/recovery.md) · [Verification log](../tests/verification.md)


## Demonstration checkpoint

26 December 2026: saved a separate 13-demo-ready.pkt copy. Exported D1 running and startup configurations using Packet Tracer Config > Global Settings > Export. Both exports contained 3,210 bytes with identical SHA-256. These D1 exports preceded the endpoint failover test; both links were restored and configuration saved afterward. B1 replacement and saved-file reopen results are above. The later [endpoint failure and wider regression](../evidence/switching.md#endpoint-path-validation-after-device-recovery) passed. At that checkpoint, the five remaining standalone device exports and independent review were pending; see fleet backup completion below. The complete saved topology is not a substitute for those text exports.

## Fleet backup completion

On 26 December 2026, all seven IOS devices in the current 13-demo-ready.pkt were exported through the simulator's native Config > Global Settings controls. The seven running/startup pairs were non-empty, had correct hostnames, and had matching SHA-256 within each pair. D1 and B1 were freshly exported and matched their previous exports byte-for-byte. All four switch VLAN databases were inspected separately. The current topology checkpoint was re-hashed because its saved file changed between sessions; no assertion is made that the binary is identical to the previous checkpoint.

| Device | Running and startup bytes (each) | Pair check |
|---|---:|---|
| D1 | 3,210 | Equal |
| A1 | 3,253 | Equal |
| A2 | 3,142 | Equal |
| B1 | 3,179 | Equal |
| SYD-R1 | 2,880 | Equal |
| MEL-R1 | 1,831 | Equal |
| ISP | 796 | Equal |

Raw text files, full hashes and separate VLAN inventory remain private. The complete topology also preserves AP and endpoint settings that IOS exports do not cover. Prior B1 replacement recovery and permitted/denied flow checks satisfy the simulated recovery requirement; the other devices have not been individually rebuilt. Independent reviewer sign-off is a separate assessment milestone.
