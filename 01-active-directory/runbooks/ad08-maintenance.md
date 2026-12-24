# AD-08 · Maintenance checklist

Directory support uses this manual schedule when the lab is active. Run the session checks at startup, the weekly checks during the first lab session of each week, and the backup check before any GPO change. Record the date, outcome and follow-up in the maintenance log.

| Cadence | Check | Evidence and action |
| --- | --- | --- |
| Each session | DNS | Resolve the DC A record and domain LDAP SRV through the client resolver. Investigate client DNS settings and server health if either fails. |
| Each session | DHCP | Compare the workstation lease with the server scope and lease list. Record server, address, expiry and DNS options. Investigate unexpected servers, no leases or a depleted pool. |
| Weekly during active lab use | Events | Review System, DNS Server, Directory Service, DHCP Server and workstation GroupPolicy logs. Record new failures with event source, ID and time. Escalate repeated failures. |
| Before changes and weekly during active lab use | Backup freshness | Record the GPO GUID, Backup ID, date and storage location. Test recovery from the saved backup after significant changes. Maintain a separate backup copy outside the DC before relying on it for host loss. |

## Recovery boundaries

A GPO backup covers the backed-up GPO. Track link placement, enabled state and order separately. It does not back up domain accounts, AD-integrated DNS, DHCP leases, SMB data or the DC operating system. Document domain recovery separately using AD DS system state and an isolated restore environment. Record backup location, recovery credentials handling, network isolation, validation and the point beyond which a failure needs escalation. No domain recovery has been exercised.

## Share rebuild acceptance

In a clean isolated lab copy, recreate the Finance test share and reconstruct the account-to-global-group-to-domain-local-group chain. Verify the domain local group receives SMB Change and NTFS Modify. Check one approved Finance identity can read, create and edit a disposable file and one Sales identity receives Access Denied. Preserve the baseline lab while testing the rebuild. Record copy identity, commands, timestamps and the positive and negative evidence. The server-side rebuild and client acceptance passed. See the [dated rebuild report](ad08-share-rebuild-report.md).

### Rebuild procedure in the lab copy

1. Shut down both source guests and create full VMware copies. Configure both copies on a new LAN Segment before power-on. Keep their guest hostnames and IP configuration unchanged inside the new segment so the copied domain and client still agree. Record copy labels and confirm both adapters use the new segment and have no NAT or bridge adapter.
2. Boot the copied DC first and check AD, internal DNS and DHCP. Boot the copied client and verify it resolves the copied DC and receives its lease. Record the VMware labels and the LAN Segment so console operators can identify the copy even though the guest hostnames match the originals.
3. In the copy only, build a clean Finance test resource with new names for the folder, share and domain-local group. Create the folder with inherited access disabled. Grant SYSTEM and Administrators Full Control, the new domain-local group NTFS Modify and SMB Change, and Administrators SMB Full Control. Nest GG_Finance into the domain-local group. Add a synthetic proof file and record the actual group, share and folder ACLs.
4. On the copied workstation, test the new UNC with E017 and E018 using separate fresh SMB sessions. For E017 verify proof read and create, edit, reopen and remove a temporary file. For E018 expect Access Denied on the same proof. Record before and after permissions, timestamps, and evidence.
5. Shut down the copied VMs after testing. Retain the notes and explicit identifiers for the copy. Domain recovery requires a separate system-state recovery exercise.

### Single-DC lab recovery limits

SYD-DC01 is the only writable DC in the lab. There is no replication partner to supply recent directory changes if the server is lost. Before relying on domain recovery, keep dated Windows Server Backup system state on independent storage and consider a full-server recovery backup where the original VM or OS is unavailable. Store the DSRM credential separately in the lab password manager. Select the last trusted backup and expect changes after that point to require reconciliation. In an isolated copy, a recovery owner would follow Microsoft's first-DC procedure, verify AD DS, SYSVOL and NETLOGON, resolve DC locator records, test client authentication and review directory events before any reconnect decision. This project has not demonstrated a domain restore.

[Microsoft system-state backup](https://learn.microsoft.com/windows-server/identity/ad-ds/manage/ad-forest-recovery-backing-up-system-state) · [Microsoft first-DC recovery](https://learn.microsoft.com/windows-server/identity/ad-ds/manage/ad-forest-recovery-perform-initial-recovery)



