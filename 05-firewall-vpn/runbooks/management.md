# Management access change | FW-02

This chronological runbook preserves the information available at each stage. For the final configuration see the [administration record](../architecture/administration.md) and [recovery checks](FW05-recovery-results.md).

## Verified baseline

B27: The operator requested mode 600 on the local configuration copy and compared it byte for byte with the active file. The comparison succeeded. This copy shares the firewall disk and has not been restored. Off-device backup and clean recovery remain open.

## Proposed sequence

1. Keep console access. Identify the installed rule model. Confirm that the configuration still matches the B27 copy before writing.
2. Stage M1 on LAN inbound, IPv4 TCP, quick pass, source 10.84.17.98/32 with any source port, destination 10.84.17.97/32 on 443. Log the initial packet and keep state. Retain the existing management exceptions during staging.
3. Check generated rule order and use a fresh pinned HTTPS connection. A successful request while the automatic exception is active does not identify the matching rule.
4. With console recovery available, retire overlapping passes in stages. Confirm a fresh M1 connection and correlate the source, destination, time and rule log. Test a second unapproved source against the same listener. Require a logged denial.
5. Run M2 only with a working S1 control. Stop on unexpected access or management loss. Revert the last change from console using the known baseline and repeat the controls. Do not count a local copy as clean recovery.

## B28 | Candidate preparation

The console confirmed the filter model files exist. The installation image contains Filter model version 1.0.5. Fourteen candidate field names were checked against that image. The extracted script matched the source by SHA256. This is an offline check only. Validate the candidate on the running guest and inspect LAN rule ordering before saving. No policy was applied.

## B29 to B31 | First live dry run

Two mount attempts failed before the operator supplied cd9660 as a single filesystem type. B31 matched the backup and LAN address. The model accepted the candidate without saving or reloading. Two existing LAN passes had sequences 1 and 11. M1 also requested 1, so model acceptance alone did not establish unambiguous ordering. Do not stage this version.

The revised candidate moves the first existing LAN pass to 2 and keeps the second at 11. It checks the proposed serialized order and NAT mode in memory. The revised ISO payload matched its source by SHA256. Guest validation is pending. Automatic management exceptions may still take precedence.

## B32 | Revised dry run passed

The running guest matched the local backup and LAN address. The candidate placed ATLAS-M1 first, followed by the existing passes at 2 and 11. The in-memory check reported automatic NAT. No save or reload occurred. Next verify persistence and inspect the active filter independently. Neither NAT translation nor M1 traffic has been demonstrated.

## B33 | Management rule saved

The operator staged ATLAS-M1 after the baseline comparison passed. The script read the saved configuration and found exactly one entry with that description. It did not request a filter reload. Existing LAN passes and the automatic management exception were retained. Verify the active rules in order before attributing any new session to M1.

## B34 | Active rule order

The filter reload returned OK. PF showed a logged, stateful quick TCP pass from 10.84.17.98 to 10.84.17.97 on HTTPS via em1. A logged quick HTTPS pass from any source on em1 to the firewall appeared earlier. It can match the same connection first. The broad LAN network pass remained below M1. Capture counters before and after a fresh pinned request. Do not attribute a successful GET to M1 without rule evidence.

## B35 | Before the client probe

PF rules 72 (HTTP to self), 73 (HTTPS to self) and 74 (M1) each reported zero evaluations, packets, bytes and states. These numbers identify rules in this loaded ruleset only. Compare packet and byte deltas without a reload. The client probe requests the certificate and then opens a separate pinned HTTPS connection. A single run can therefore produce multiple connections.

## B36 | Rule shadowing observed

All four counters started at zero for each rule. After the operator probe, the active ruleset showed the following counts.

Rule | Evaluations | Packets | Bytes | Current states
---|---:|---:|---:|---:
72 HTTP to self | 2 | 0 | 0 | 0
73 HTTPS to self | 2 | 61 | 18793 | 2
74 M1 | 0 | 0 | 0 | 0

The earlier quick HTTPS pass handled traffic while M1 was never evaluated. The two states are consistent with the certificate check and GET. The counters alone do not establish the HTTP status or exact client tuple. This guided test failed the M1 attribution objective.

Next, verify the saved rule and console recovery path. Test removal of the automatic management exception separately from retiring broad LAN passes. The setting affects the automatic HTTP and HTTPS exceptions together. Retain console access, compare fresh counters by rule content after reload, and restore the exception on loss of management. A separate negative control is required after narrowing the remaining passes.

## B37 | Pre-change check passed

The read-only check confirmed M1 on the expected management interface and two enabled LAN fallback passes. No change was made. Keep the local console and recovery media available. Verify the new local backup before reloading. Compare M1 by address and port because PF rule numbers can change.

## B38 | Post-reload baseline

The pre-change local copy matched the configuration by SHA-256. Filter reload returned OK. The filtered em1 TCP listing showed only M1, now @72 (previously @74), with zero evaluations, packets, bytes and states. Both broad fallback passes were retained. Repeat the pinned HTTPS probe and compare counters before tightening access. Recovery remains untested.

## B39 | Management access retained

The management client reached 10.84.17.97 from 10.84.17.98 via ens32. The certificate fingerprint matched and the HTTPS request returned HTTP 200. Compare M1 packet and byte counters on FW05 against B38 before attributing the pass to M1. Both fallback passes remain enabled.

## B40 | M1 matched the management probe

Snapshot | Evaluations | Packets | Bytes | Active states
---|---:|---:|---:|---:
B38 before probe | 0 | 0 | 0 | 0
B40 after probe | 2 | 60 | 18,706 | 0

The logged quick stateful pass on em1 matched 10.84.17.98 to 10.84.17.97 over TCP 443. The B39 response and counter increase establish the positive test. The earlier automatic HTTPS rule had handled the traffic in B36. No live state was captured at B40. Disable both broad passes with console recovery available, then repeat M1 and verify denied traffic separately.

## B41 | LAN pre-change check

The console check verified M1 and confirmed both fallback passes were enabled. No configuration changed. Keep local console access and the recovery media mounted. After disabling the two passes, inspect the active rules, repeat the management test with a fresh connection and verify a denied flow. If management fails, restore the two passes from the console and reload after a successful save. Rollback remains untested.

## B42 | Both LAN fallback passes disabled

The local pre-change copy matched by SHA-256. The operator disabled sequences 2 and 11 and reloaded the filter successfully. The filtered PF listing showed two block rules and one logged stateful TCP pass from 10.84.17.98 to 10.84.17.97 on port 443. The IPv4 block on interfaces other than em1 guards against spoofing. This listing alone cannot verify denial. Repeat M1 with a new connection and correlate a negative test with a logged block. Keep console recovery available.

## B43 | Client regression after removing both fallback passes

The management client at 10.84.17.98 reached the pinned HTTPS endpoint at 10.84.17.97 and received HTTP 200. The same client timed out opening TCP 80 after 5,002 ms (curl exit 28). Check the inbound em1 filter log for a matching block before attributing the timeout to policy. This supplemental HTTP check does not cover M2, which targets the application server on TCP 8080.

## B44 | Filter log correlation

After the fallback change, em1 recorded a TCP SYN from 10.84.17.98 to 10.84.17.97 on port 443 as pass (rule 72). Twenty seconds later rule 9 blocked a SYN to port 80 and four retransmissions over four seconds. The source port and initial TCP sequence number stayed constant. This explains the B43 timeout. These are five packets for one connection attempt. The firewall clock differs from the recording host, so correlation uses the flow, event order and relative times. Check clock alignment before cross-system incident analysis. M2 still requires the application endpoint and S1 control.

## B53 | Proposed separate administration network

The operator approved a dedicated host-only administration plane to reduce manual console entry. It will preserve the six original test LAN segments, add no NAT or external uplink, use key-only SSH with verified host keys, and restrict administration to the Windows host. Application and VPN tests must use the original zone addresses and routes. Disable forwarding on clients and check the firewall management interface policy. Deployment remains pending. The four VMs were suspended; the last verified S1 result was the B52 dry run. Native VM startup returned an error and no running VM was observed. No new network configuration or successful SSH connection has been verified.

## B54 | Management network established

VMnet2 is host-only with a connected host adapter and DHCP disabled. The Windows address is 172.31.250.1/24 with no gateway on this adapter. FW05 was shut down cleanly, its VMX backed up, then a seventh adapter attached to VMnet2. The original six adapter lines were unchanged and all six IPv4 assignments appeared after boot. The OOB interface and SSH service have not yet been configured in the guest. Six Linux seed images were prepared with key-only SSH and no management gateway; their live boot and isolation tests are pending. VMware CLI screenshot capture could not see the UI session VM, so this entry uses observed console transcription.
