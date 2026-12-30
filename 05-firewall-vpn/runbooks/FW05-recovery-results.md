# CHG-FW05-01 | Clean-instance recovery results

**Result:** Functional recovery passed in an isolated VMware Workstation lab. Operator-led installation and host-key check, AI-assisted orchestration and analysis. No production traffic. See the [approved change and rollback](FW05-change-recovery.md) and [verification log](../tests/verification.md).

## Rebuild record

1. On 29 December 2026 export the pre-change configuration to encrypted storage. Verify the encrypted artifact after transfer and the decrypted copy against the original SHA-256. Keep passphrase recovery separate. B99 proved rollback on the original system.
2. On 30 December verify the exported copy again and decrypt the re-import using the original firewall as a utility host. Compare the local DPAPI-recovered passphrase and verify the recovered XML digest. Check all five files after extracting the private recovery ISO. This exercise did not prove recovery after loss of both the original host and key store.
3. Suspend the original firewall and clients. Create a new 32 GB disk, reproduce the seven isolated NIC mappings and install OPNsense 26.7 on ZFS. Keep the installer attached through shutdown. With the VM off, switch to disk-first boot and select the recovery ISO. Do not run both firewalls together.
4. Verify the installed root and pool. Preserve the clean configuration, restore the verified XML and reboot. Rebuild the separate host-only SSH listener and compare the new host key with the console before enrolment. B108 confirmed a healthy ZFS root, all interfaces, tunnel, PF, three translations and the VPN listener. No IPv4 default route was present.
5. Resume the saved clients in pairs. Verify each flow from its zone address. Match the client result with PF action, interface, source port and destination. Check the external HTTP log and translated states. Test both VPN identities with their existing profiles.

## Final retest, B109

30 December 2026, 23:44:54 to 23:47:38 AEDT. All ten zone checks passed. Numbers below are client source ports unless marked as translated. Negative tests timed out with curl exit 28 and matching block records.

| Zone | Approved path | Isolation control |
|---|---|---|
| Management | M1 pinned HTTPS 200, em1 pass | M2 App TCP 8080 blocked, em1 48620 |
| Staff | S1 App marker, em2 49546 | S2 GUI TCP 443 blocked, em2 45776 |
| Server | A1 Outside HTTP, em3 47334 to WAN 14931 | A2 GUI blocked, em3 58278 |
| Guest | G1 Outside HTTP, em4 49904 to WAN 57125 | G2 App blocked, em4 47228 |
| DMZ | D1 Outside HTTP, em5 53430 to WAN 28729 | D2 App blocked, em5 36244 |

For A1, G1 and D1 the translated source was 198.51.100.1. The outside service logged HTTP 200 from that address. B99 had demonstrated D1 failure during maintenance, G1 continuity and D2 isolation. All three expected outcomes after rollback were reproduced on the clean instance.

W2 blocked outside HTTPS on em0 (57230). W1 passed UDP 1194. A fresh Worker attempt returned AUTH_FAILED on both peers and no App route (lookup exit 2), despite the client process exiting 0. Control authenticated via Local Database, negotiated AES-256-GCM and routed through tun0. V1 returned the App marker (ovpns1 42602). V2 blocked GUI access (ovpns1 56786). The tunnel and its routes disappeared on disconnect.

## Differences and handover

The post-boot XML digest changed. The field comparison found 17 differences across revision metadata (2), the dynamic OpenVPN interface (7), certificate UUID/CSR fields (6) and CA fields (2). No differences were reported in the filter, NAT, OpenVPN or system sections. Three local certificate references resolved. The comparison did not establish byte identity, the cause of each change or a complete PKI audit.

The host measured 14 h 55 min 58 s from recovery VM start at 08:51:40 to final verification. This includes unattended gaps and retries. Actual service downtime and active repair time were not measured. The final run took 164 seconds. Firewall and client timestamps differed by about 11 hours despite their UTC labels. Correlate by flow tuple and sequence until clock synchronisation is verified.

Network Operations owns weekly M1, S1 and G2 checks and quarterly restore rehearsals. Escalate any unexpected allow immediately. Keep the original suspended until the replacement is offline. Client state, external logs, SSH bootstrap and post-backup changes require separate handling. Treat plaintext recovery media as sensitive and detach it after validation. A future drill should use independent key escrow and a fresh utility host.
