# CHG06-014 | Disposable monitoring configuration recovery

**Scope:** AI-assisted live lab, Zabbix 7.0.22, 28 December 2026 UTC. Restore only a purpose-built disposable monitoring host definition. Existing SVC06 and Zabbix server hosts are not deletion targets. The user approved a limited-time token and the loss of disposable test history.

## Backup, recovery and stop conditions

- Verify the loopback dashboard tunnel, pinned SSH identity, active collector, unique disposable host name and pre-change host identifiers.
- Create a host without network interfaces or linked templates, one unsigned loopback-only trapper item, and one warning trigger. Submit 1 (healthy), 0 (problem), 1 (recovery). Check stored values, event IDs and independent local notification journal.
- Use configuration export in JSON format for the single disposable host. Persist it to the workstation's private Lab backup directory and independently verify SHA-256, readback, host scope, item and trigger. Do not delete on mismatch.
- Delete only the verified original disposable host ID after confirming protected host IDs are different. Confirm the test definition is absent.
- Import the unmodified backup with creation-only rules for hosts, items and triggers; group creation and all update/delete-missing rules are off. Verify the group, description, state, trapper type, key, allowed sender, retention, expression and severity match the original; require new identifiers.
- Verify the rebuilt item history and trigger events are empty before sending values. Wait for the collector configuration cache to reflect the new IDs, then confirm a repeat problem/recovery cycle on the rebuilt trigger. Confirm notification delivery and protected host identities.
- Stop on ID mismatch, unverified backup, missing events or incomplete samples. Keep the backup and logs; never delete or modify a protected host. If a recovery probe is left in failure state, reset only the disposable value to 1.
- Disable the temporary API token immediately after the verification. Keep raw logs and backup outside the Git repository; no token in files or command-line arguments.

## Observed first attempt and recovery checkpoint

The initial attempt created the disposable host (10681), item (50729), and trigger (25239) and submitted a healthy value. A PowerShell History alias shadowed a helper function. The process stopped before deletion. The helper was renamed; a second attempt verified and reused the exact original IDs instead of creating a duplicate.

| Check | Result |
| --- | --- |
| Pre-restore problem and recovery | Events 147 and 148; 06:50:59 and 06:51:07 UTC, local problem and recovery journal entries confirmed. |
| Pre-restore data | Five stored samples; most recent value 1. |
| Workstation backup | Verified 1,860 bytes; SHA-256 3f50c7af35eb92bf40659861663caed8aee4ed6289a114f53d32760b7f5afa0a. |
| Clean absence | Original disposable host no longer found at 06:51:11 UTC. |
| Restored definition | Host 10682, item 50730, trigger 25240; configuration fingerprint identical. |
| History and events | No pre-restore observations or events on the new identifiers. Configuration export does not restore historical samples or event records to the new definition. |
| Protected host identities | SVC06 (10680) and Zabbix server (10084) unchanged at the deletion gate. |
| Post-restore alarm and recovery | First send accepted, but new item history was empty during the 90-second wait. Post-only retry confirmed a fresh healthy sample at 06:53:41 UTC, then problem 149 at 06:53:42 and recovery 150 at 06:53:50. Both notifications were sent and matched the local journal. Five new samples, latest 1. |

This is configuration-only recovery, not full PostgreSQL disaster recovery, a collector OS rebuild or a guarantee of production RTO/RPO. The original configuration backup and test history loss are scoped to the disposable definition, not existing SVC06 history. Shared dashboard, action, media type, users and Zabbix server configuration are not included. Use a database backup and separately validated server recovery process for those wider requirements.

## References

- [Zabbix 7.0 configuration.export](https://www.zabbix.com/documentation/7.0/en/manual/api/reference/configuration/export)
- [Zabbix 7.0 configuration.import](https://www.zabbix.com/documentation/7.0/en/manual/api/reference/configuration/import)
- [Zabbix 7.0 host.delete](https://www.zabbix.com/documentation/7.0/en/manual/api/reference/host/delete)

## Final verification and handover

The initial post-import problem was not a failed configuration comparison: the sender accepted a value but the newly assigned item ID had not recorded it. Cache propagation was a plausible explanation; the root cause was not proven. A separate post-only retry used the same backup hash and the exact new identifiers, with no further deletion or import. The new item received a fresh healthy sample; the repeat 0-to-1 sequence produced a problem and recovery. Both events appeared as Sent in the notification record, with independent local journal entries. The live frontend displayed the post-restore event as resolved by the trigger (eight-second duration), with no live acknowledgement.

Configuration restoration completed within the same UTC second as clean absence (06:51:11); validated alarm readiness was observed by 06:53:54 UTC, 163 seconds later. This is observed lab timing, not production RTO. The five pre-restore samples and previous events were not restored to the new IDs. SVC06 and Zabbix server IDs were reverified unchanged after the post-cycle. The temporary token was explicitly disabled in the frontend after its final access at 06:53:54 UTC. The disposable definition remains available in a healthy state for demonstration. No additional API token, external notification or production service change was made.
