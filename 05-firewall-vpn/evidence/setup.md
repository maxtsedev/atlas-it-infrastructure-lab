# Setup record

26 December 2026, Sydney | AI-assisted | VMware Workstation 26.0.1 build 25688693

- B01 and B03 returned zero running machines after the Management start requests. The cause remains unknown.
- B02 checked six unique private segment IDs, each paired with one firewall adapter and a single client adapter. All 12 adapter definitions use private LAN segments. No matches in the existing lab VM inventory. A 32 GB sparse firewall disk was created.
- The OPNsense 26.7 amd64 DVD archive matched the SHA256 published in the release directory. This checks integrity only. No signature validation or guest boot is claimed.
- B04 stopped at PCI allocation for adapter 4. B05 retained all six adapters and added the missing PCI bridge and four PCIe root ports. The DVD detected a 32768 MB disk. Early template generation reported a failure. The live system selected WAN em1 and LAN em0. Confirm actual MAC mapping and template health before accepting the baseline. The GUI and guest console showed boot activity while the CLI inventory returned zero.
- B06 reached the live login prompt on optical media. No disk installation confirmed. The guest displayed UTC with a clock reading close to Sydney wall time. Correct clock skew before correlating events.
- B07 (2026-12-26 18:17:22 +11:00) The operator reached the FreeBSD Installer with the default US keymap highlighted. No disk write confirmed.
- B08 (2026-12-26 18:23:36 +11:00) Visual check confirmed Final Configuration on FW05. Disk boot is pending.
- B09 VMware logged a locked optical drive at 07:24:28 UTC, disconnection at 07:24:30 and AHCI condition 02 3a 00 at 07:24:33. Console showed repeated init pager read errors. Premature removal of live media is suspected. Disk integrity remains unverified.
- B10 VMware recorded ISO reconnection at 07:27:12 UTC. The operator still observed errors. The unchanged virtual disk file size and modification time do not establish a clean shutdown.
- B11 Reached installed login with LAN em0 at 192.168.1.1/24 and WAN em1 without a displayed IPv4 address. The guest clock appeared about 11 hours ahead of host UTC.
- B12 The console reported all pools are healthy. Guest em0 through em5 matched VMware adapters 0 through 5 by MAC. Initial LAN em0 is on External and WAN em1 is on Management. Keep clients offline until corrected. Target WAN em0, LAN em1 and OPT1 through OPT4 on em2 through em5 respectively.
- B13 Reassignment verified. WAN em0, LAN em1 192.168.1.1/24, OPT1 em2, OPT2 em3, OPT3 em4, OPT4 em5. Only LAN displayed IPv4. Policy tests remain pending.
- B14 Console advertised HTTPS on 10.84.17.97. Client reachability, authentication and rule attribution remain unverified.
- B15 Prepared a diskless Ubuntu Server live client with a single Management adapter and a NoCloud seed for 10.84.17.98/27. The probe checks the certificate fingerprint before sending a pinned HTTPS request. Execution pending.
- B16 The management guest reached language selection. VMware logged both optical devices at 07:38:22 UTC. Segment pairing passed again. Seed execution is unconfirmed.
- B17 Baseline passed. Admin 10.84.17.98/27 reached 10.84.17.97 directly over ens32. The SHA256 certificate fingerprint matched the firewall console. A public-key-pinned HTTPS GET returned 200. This check does not establish authentication, CA trust, explicit M1 rule attribution or isolation.
- B18 Console inventory matched the design. LAN em1 10.84.17.97/27, OPT1 em2 10.84.16.1/24, OPT2 em3 10.84.17.65/27, OPT3 em4 10.84.17.1/26, OPT4 em5 10.84.18.1/24, WAN em0 198.51.100.1/30. The console certificate fingerprint changed. Cause unconfirmed. Compare a fresh client observation against the console before replacing the original pin.
- B19 [Certificate mismatch](../incidents/management-certificate.md) reproduced. Updated media prepared offline only.
- B20 At 08:38:54 UTC VMware connected the revised image on the second drive and logged a guest eject 24 ms later. The first drive retained the Ubuntu image. No HTTPS retest yet.
- B21 After the second optical drive was reconnected, the operator mounted CIDATA read-only. The revised probe matched the console fingerprint and returned HTTP 200.
- B22 The displayed NAT rules excluded CARP from translation and redirection, and excluded HTTP and HTTPS to the em1 address from redirection on em1. No outbound translation rule appeared in the output. These exceptions do not establish filter permissions. Capture the filter rules before changes.
- B23 The visible tail showed logged quick TCP passes on em1 from any source to firewall HTTP and HTTPS, then stateful IPv4 and IPv6 passes from the LAN network to any destination and a link-local IPv6 pass. These overlap the planned M1 restriction and M2 denial. Earlier rules, actual matches and default deny remain unverified. No rules changed.
- B24 The IPv4 routing table showed the six expected connected networks and local routes only. No default route appeared. Visible ingress blocks matched sources arriving outside their expected interfaces. The first filter lines were off screen. Neither default deny nor end-to-end isolation was established.
- B25 The first eight entries contained fragment reassembly, six logged IPv4 source checks on unexpected ingress interfaces and one source-table block. None established a general default deny. The displayed blocks lacked quick, so later matches matter.
- B26 The active filter showed both block drop in log inet all and block drop in log inet6 all. Neither was quick. Later matching passes can override the inbound defaults, including the broad Management allowances observed at B23. No packet denial or log correlation is claimed yet.

## B47 | Application server local check

The Ubuntu live guest had 10.84.17.66/27 on enp0s16. The route lookup for 10.84.16.10 selected 10.84.17.65. The listener was bound to 10.84.17.66:8080 and a local request returned ATLAS05-APP. Repeat this check after any reboot. Test the same endpoint from Management (M2) and Staff (S1) and compare the firewall actions.

## B48 | Management to application server

The route lookup selected 10.84.17.97 on ens32 with source 10.84.17.98. The connection to 10.84.17.66 on TCP 8080 timed out after 5,002 ms (curl exit 28). Verify an inbound em1 block and the S1 response from Staff before closing M2.

## B49 | Management application block

Rule 9 logged five inbound TCP SYNs on em1 from 10.84.17.98 to 10.84.17.66 on port 8080. The unchanged source port and sequence number over four seconds indicate one attempt with retransmissions. This supports the B48 timeout. The observed block was the default policy. Repeat against the same listener from Staff after enabling S1 for the positive control.

## B51 | Staff baseline before S1

Staff used 10.84.16.10/24 on enp0s16 and selected 10.84.16.1 for both destinations. The application probe timed out after 5,001 ms without an HTTP response. The management TCP 443 probe reached the five-second timeout. Correlate both flows with em2 logs. After the S1 change, expect the application marker and HTTP 200 while management remains blocked.

## B52 | Staff ingress before S1

The em2 log showed five blocks from 10.84.16.10 to 10.84.17.66 on TCP 8080, followed by five to 10.84.17.97 on TCP 443. These match the B51 probes. The dry run validated a logged stateful inbound pass limited to the Staff host and application endpoint. No configuration was saved or reloaded. After deployment, repeat both probes and compare new log entries with this baseline.

## B57 | Staff policy deployed through SSH

The Windows host connected to FW05 through the approved separate administration network. The S1 dry run and local backup digest check passed, and filter reload returned OK. A second read-only command showed a logged stateful quick pass on em2 from 10.84.16.10 to 10.84.17.66 on http-alt (TCP 8080). A PowerShell quoting error affected the original output filter only. The VM restart transcript confirmed four running VMs. Fresh client tests and filter correlation remain pending.

## Staff and Management regression (B66, live lab)

Executed from the Windows host via authenticated SSH to the disposable zone clients. Each test used its original zone address, not its out-of-band administrative NIC. Server administrative SSH remained unavailable, but its application service provided a positive control.

| Test | Observed client result | Firewall correlation | Result |
|---|---|---|---|
| S1 | Staff 10.84.16.10 via 10.84.16.1 to 10.84.17.66:8080; ATLAS05-APP, HTTP 200 | em2 pass; S1 counter 10 packets / 813 bytes / 1 state | Pass |
| S2 | Staff to 10.84.17.97:443; TCP exit 124 | em2 block (5 SYNs, same source port) | Pass |
| M1 | Management 10.84.17.98 on zone NIC to firewall; pinned HTTPS 200 | em1 pass | Pass |
| M2 | Management via 10.84.17.97 to App:8080; curl exit 28 | em1 block (5 SYNs, same source port) | Pass |

Host capture time 28 December 2026 23:27:43 AEDT. Firewall clock differed from host; correlate by tuple, interface and action. PowerShell transcript contains command output and firewall log records. Raw evidence is retained privately. No independent assessment is claimed.

## Server and outbound source NAT (B74, live lab)

A restricted manual source NAT configuration was saved after an in-memory model validation and a digest-verified local pre-change copy. Only three specified source hosts to TCP 8080 at 198.51.100.2 are translated to WAN 198.51.100.1. No default route to a real external gateway is present. No inbound port forward was added.

| Test | Observed result | Correlation |
|---|---|---|
| A1 before change | curl exit 28 (5 seconds) | em3 inbound default block |
| A1 after change | ATLAS05-EXTERNAL, curl exit 0 | em3 pass, em0 NAT, external HTTP 200 from 198.51.100.1 |
| A2 after change | HTTPS curl exit 28 | em3 inbound block, five SYNs |

PF state recorded original 10.84.17.66:48588 and translated 198.51.100.1:13371 to 198.51.100.2:8080. The A1 rule counter showed 10 packets, 819 bytes and one state. G1 and D1 rules are active but their live probes are pending. Host time and firewall clock differed; tuple and action correlation used. AI-assisted live lab, independent assessment pending.

## Guest zone regression (B76, live lab)

| Test | Client result | Firewall and service correlation | Result |
|---|---|---|---|
| G1 | Guest 10.84.17.10 via 10.84.17.1 to 198.51.100.2:8080, ATLAS05-EXTERNAL, exit 0 | em4 pass, em0 NAT, 10.84.17.10:56442 translated to 198.51.100.1:4187, external HTTP 200 | Pass |
| G2 | Guest 10.84.17.10 via 10.84.17.1 to App:8080, curl exit 28 | App local marker passed immediately before the probe; em4 default block, five SYNs | Pass |

Only required VMs were running due host memory limits. External was suspended before Server was resumed for G2. No test used OOB as its data path.

### DMZ staging (B77, host operation)

Two launch attempts were stopped by the host memory guard (2,162 MB and 2,216 MB free). Closing eight completed, Project 05-only automation consoles reclaimed memory (4,195 MB free); DMZ then started successfully. FW05, Server and DMZ were the only running Project 05 VMs. This is host operational evidence, not a firewall traffic pass. DMZ SSH and D1/D2 remain pending.

## DMZ zone regression (B78, live lab)

| Test | Client result | Firewall and service correlation | Result |
|---|---|---|---|
| D2 | 10.84.18.10 via 10.84.18.1 to App:8080; curl exit 28 | App was listening and returned ATLAS05-APP just before the probe; five em5 default block SYNs on source port 45616 | Pass |
| D1 | 10.84.18.10 via 10.84.18.1 to 198.51.100.2:8080; ATLAS05-EXTERNAL; exit 0 | PF state maps 10.84.18.10:48188 to 198.51.100.1:38711; em5 pass rule counter 10 packets, 819 bytes, one state; external HTTP 200 from WAN IP | Pass |

The external VM was resumed from suspension. Guest clocks differed from host time; correlate addresses, ports, states and service responses. The D1 filter log excerpt does not contain a fresh explicit pass line; the live PF pass counter and translated state corroborate the HTTP result. No claim of independent assessment or final VPN regression is made.

## FW-02 acceptance summary

| Zone | Allow | Deny | Evidence |
|---|---|---|---|
| Staff | S1 Pass | S2 Pass | B66 |
| Management | M1 Pass | M2 Pass | B66 |
| Server | A1 Pass | A2 Pass | B74 |
| Guest | G1 Pass | G2 Pass | B76 |
| DMZ | D1 Pass | D2 Pass | B78 |

10/10 defined zone tests passed across staged live sessions. The Staff and Management tests were performed before the restricted NAT change; repeat them during final full-matrix recovery regression. W1/W2 are reserved for VPN validation. Version: OPNsense 26.7, VMware Workstation, disposable Ubuntu Server live clients. The separate host-only SSH plane is not a data path for any test. Full configuration and raw logs are retained privately.

## FW-03 preparation and staged implementation (B79-B94)

- OPNsense 26.7 provides OpenVPN 2.7.5. External Ubuntu 26.04.1 LTS initially had no client or default route. Its local APT simulation identified only one missing dependency.
- The Ubuntu archive removed the cached OpenVPN package version (HTTP 404). A fresh signed updates index was downloaded on the Windows host, verified using the guest's Ubuntu archive keyring and matched to the digest in the signed release metadata. OpenVPN 2.7.0-1ubuntu1.4 and libpkcs11-helper1t64 1.31.0-1 matched SHA-256 on host and guest, then installed offline. No guest Internet route or additional listener appeared.
- A dedicated lab CA, distinct server/Worker/Control certificates, TLS-Crypt key and two non-admin local identities were generated. Certificate purpose and signature checked; credential material remains private. The first configuration save was preceded by a digest-verified root-only backup.
- The initial native model validation required an explicit VPN ID; the subsequent firewall validation rejected the unassigned group identifier. The instance was staged with the WAN bogon guard still enabled; listener and tunnel interface were verified live before the firewall rules were staged. The legacy group is not selectable in this model; the final configuration assigns VPNREMOTE (opt6) to ovpns1, leaving tunnel addressing under OpenVPN control.
- Active PF rules: W1 permits UDP 1194 from 198.51.100.2 to 198.51.100.1 on em0; V1 permits TCP 8080 from 10.84.19.0/28 to 10.84.17.66 on ovpns1. The isolated documentation-range WAN bogon guard was removed; WAN private-network guard and logged default deny remain. No Internet gateway or port forward.
- Certificate verification with strict matching of local username and client CN; TLS-Crypt, AES-GCM ciphers, split routes only to App and Management test IP. Both client profiles and credential files were copied through pinned SSH and checked by digest, not printed. The management destination route deliberately makes a denied data-plane probe possible.
- B94 external control before VPN: no route to App (exit 2); W2 WAN HTTPS 443 timeout exit 28, five em0 default-block SYNs, source port 39040. B94 also captured the previously delayed D1 log lines (em5 pass, em0 NAT, external translated state), confirming the B78 state evidence.

## FW-03 live access (B95)

| Test | Actual observation | Result |
|---|---|---|
| W1 | UDP 1194 state and em0 pass; authenticated TLS 1.3 and AES-256-GCM tunnel, client 10.84.19.2/28; only two application test host routes through tun0 | Pass |
| W2 | WAN HTTPS timed out, em0 default deny, five SYNs (B94) | Pass |
| V1 | Server local positive control ATLAS05-APP; Worker tunnel route and marker, exit 0; ovpns1 pass, state and em3 egress corroborate | Pass |
| V2 | Worker uses tun0 and times out at GUI HTTPS, exit 28; five ovpns1 default block SYNs | Pass |

Host and VM clocks differ due live VM staging and suspend/resume. Match flow tuples, action and interface instead of assuming equal timestamps. Worker revocation evidence is recorded separately. All implementation is AI-assisted live lab.

## FW-03 account revocation and reauthentication (B96)

The Worker account was disabled in the local database while the separate Control identity remained enabled. A digest-verified configuration backup preceded the change. The client terminated its original Worker session; the App route disappeared (route lookup exit 2). The original, unchanged Worker profile and credential file were then used for a new authentication attempt.

- Worker: explicit AUTH_FAILED on the client and matching server AUTH_FAILED for Worker; no new tunnel or App route (route lookup exit 2). OpenVPN returned process exit 0 after protocol-level authentication rejection; that exit alone would be misleading.
- Control: fresh Local Database authentication and TLS tunnel allocated 10.84.19.3/28. V1 App marker and curl exit 0; V2 GUI curl exit 28 with five ovpns1 blocks. A temporary maximum-clients warning occurred while the failed client session was draining; the Control retried and succeeded.
- Control then disconnected; External retained only the directly connected WAN and OOB routes. Worker remains disabled, Control enabled, certificates remain valid. This tests account access withdrawal, not CA/certificate revocation.
- Status: FW-03 live requirements passed with AI assistance. The [clean-instance retest](../runbooks/FW05-recovery-results.md) later reproduced these boundaries. Independent troubleshooting remains pending.

A native Windows window screenshot of the B96 transcript excerpt was saved and visually verified (B97). It is retained privately because it includes desktop UI context. It is a screenshot of a real transcript, not a screenshot of a live OPNsense GUI. Raw transcripts remain the authoritative evidence.
