# Operations plan | Design

Use Ubuntu Server, Zabbix with a local database and web frontend, SNMPv3 read-only access, rsyslog, dnsmasq, dig, tcpdump and Wireshark. Check package compatibility before installation. Use UTC on both guests. Record host offsets, clock skew and last sync before and after every run. Preserve original timestamps. Avoid calculating durations across unsynchronised clocks.

## Baseline and maintenance

The shift operator checks freshness, clock drift and a known DNS answer at shift start and after changes. Sample every 60 seconds for 30 idle and 30 normal-use minutes. Record count, gaps, median, p95 and maximum for RTT, CPU, memory and disk plus DNS success and reachability. Separate startup periods. Review weekly and after changes. These provisional thresholds are unvalidated.

| Trial | Controlled change | Expected signal and independent control | Rollback |
|---|---|---|---|
| Offline | Gracefully halt SVC06 | Three failed polls and failed client request. Check monitor health and console | Power on and verify listeners |
| DNS | Stop dedicated DNS unit only | Two failed known-answer queries while SNMP succeeds | Start unit and check answer and negative name |
| CPU | Lower cloned trigger below observed utilisation | Five-minute mean crosses test threshold while DNS works | Restore 85% draft threshold |
| Disk | Raise cloned free-space threshold above measured free percentage | Warning for five minutes with unchanged free bytes | Restore 15% draft minimum |
| Latency | Lower cloned RTT threshold against positive measurements | Three samples exceed test threshold. No real degradation claimed | Restore max of 20 ms and three times baseline p95 |
| DHCP | Stop separate DHCP unit on isolated network | Two fresh lease attempts fail while static DNS works | Restart and renew test lease |
| Visibility | Stop target SNMP agent only | No fresh data for three minutes while client DNS returns correct value | Restart agent and confirm advancing timestamps |

Save original settings and baseline first. Change one variable per trial, set a rollback deadline and keep console access. Abort on unexpected impact. Never fill storage or saturate CPU. Use a local event action and record problem and recovery delivery separately from state transitions. Require two healthy samples, repeat the original user action and check a peer or negative control. Record failed attempts too. Check polling gaps, caching and brief boot delays before tuning noisy triggers. Correlate SNMP uptime with a timestamped service event and a matching remote syslog entry.

## Escalation and evidence

Escalate confirmed client impact to the service owner and telemetry gaps to monitoring support. Open a new manual [service desk](../03-service-desk/README.md) ticket per incident. Preserve actual IDs and timestamps. Do not reuse historical tickets. Record detection, acknowledgement, impact, escalation, evidence, rejected hypotheses, cause, fix, prevention, closure and next-shift owner. Capture only the lab DNS transaction. Compare query ID, tuple, response code and elapsed time in Wireshark. A missing reply alone cannot identify the cause. Keep captures private.

Export a disposable host definition before changes and weekly. Record version, dependencies and checksum privately. Rebuild an empty test definition with matching dependencies, verify missing checks before import, restore and compare items, intervals and triggers. Reapply secrets privately. Repeat a failure and recovery with an unaffected control. Configuration export alone excludes historical readings. Review restore quarterly.

## First boot | 27 December 2026

The operator used Workstation after vmrun reported a communication error. The monitor used 2 GiB during installation, with the second adapter set to start disconnected. At 13:27:15 UTC on 26 December, VMware attached the Ubuntu server ISO and the local CIDATA ISO. EFI selected the installer at 13:27:16 UTC (00:27:16 AEDT the next day). These events establish media attachment and boot selection only. Confirm the running OS, clock, addresses and routes separately.

At 2026-12-27 00:33:00 +11:00 the Ubuntu Server 26.04.1 installer reported installation complete after the operator submitted the profile. The console listed GRUB installation and OpenSSH unpacking. The next check is a disk boot and local login followed by listener and route checks.

## Installed system | 27 December 2026

VMware disconnected the installer at 13:33:15 UTC on 26 December and selected the Ubuntu EFI entry six seconds later. The operator reached a local shell on noc06 running Ubuntu 26.04.1 LTS, kernel 7.0.0-30-generic. The login summary showed 22% root disk usage, 16% memory usage and zero swap usage. These are single readings. The guest displayed 00:36 UTC on 27 December while the host was around 00:36 AEDT. Investigate a possible eleven-hour lead before correlating events. No SSH connection or network isolation test has been verified yet.

## First console checks | 27 December 2026

The operator ran timedatectl, ip -br a, ip route, ss -lnt, free -h and df -h /. The first NIC was up at 172.29.66.10/24, the second down. Only the connected IPv4 route was present. TCP 22 listened on IPv4 and IPv6. This does not prove remote authentication or complete isolation. Root usage was 24% with 17 GiB available. Memory available was 1.2 GiB with no swap used.

The guest reported 00:37:48 UTC on 27 December. A subsequent host reading was 13:38:28 UTC on 26 December. The guest was approximately eleven hours ahead. Samples were not simultaneous. Guest RTC matched guest UTC, NTP was active but unsynchronised, and periodic VMware time sync was disabled. Preserve the original readings. Check the host time source from the guest before correction and retest after reboot. Exclude this interval from incident durations.

### Clock investigation

VMware Tools reported 2026-12-26 13:39:50 on the UTC-configured guest. The following guest UTC reading was 2026-12-27 00:39:52. Sequential readings support an approximately eleven-hour lead. Periodic VMware sync was disabled. This explains why periodic host correction was unavailable, but does not establish what caused the original offset. Use fresh host time for the isolated guest before monitoring begins. Verify the result immediately and after reboot.

### Clock correction and retry

The first host lookup failed due to a typing error. The operator repeated the command with the correct utility name. VMware logged periodic sync changing to enabled at 13:44:50 UTC on 26 December. The console and VM configuration agreed. Guest UTC was 13:44:52 and a later host query returned 13:45:20. The previous eleven-hour discrepancy is no longer evident. The 28-second separation includes operator delay. Compare both clocks in a single command sequence before writing the RTC. Repeat after reboot.

### A17 | Clock retest before reboot

On 26 December 2026 the operator ran the three checks in one shell sequence. Guest UTC showed 13:47:02, VMware host time 13:47:03 and both system UTC and RTC 13:47:03. The one-second spread is consistent with sequential sampling. The guest reported synchronised with guest NTP inactive. No manual RTC write was necessary. Reboot persistence remains untested.

### A18 | Reboot persistence

VMware logged a new Ubuntu EFI boot at 13:50:36 UTC on 26 December 2026. At 13:53:18 UTC the guest, host and RTC matched to the displayed second. VMware time sync remained enabled, guest NTP inactive and the system clock reported synchronised. The login banner still showed the old system summary. Use live readings for correlation. This verifies one reboot against the host clock. External time accuracy and long-term drift remain untested.

### A19 | Operator and viewer groups

On Ubuntu 26.04.1, the operator created nocread and nocviewer, then added the viewer with usermod -aG. The id output showed nocviewer (UID 1002) with primary group nocviewer and supplementary groups users and nocread. The group database listed nocviewer under nocread (GID 1001). The operator account nocops belonged to sudo and did not appear in nocread. The viewer did not appear in sudo. Effective file access remains a separate test.

### Host-only management | 27 December 2026

The monitor now has a third NIC on the existing VMware host-only network. The first two NICs remain on the private LAN segment. The client adapter remains disconnected. The management network is shared with other lab definitions. The intended guest configuration uses one IPv4 host route back to the workstation, no gateway and no forwarding. The management SSH policy requires a dedicated key and a specific operator and source. These are management controls, not a guarantee of layer-two isolation. Bind future DNS, DHCP, SNMP and syslog services to the private lab addresses only.

The first start failed because all direct PCI slots were occupied. The operator added a virtual PCI bridge, moving the disconnected client adapter and the management adapter behind it. The original service-facing adapter and storage retained their slots. The subsequent EFI boot selected Ubuntu and connected the management media. Guest policy and remote authentication require separate evidence.

### M03 and M04 | Management verification

The guest showed the service NIC up on the original subnet, the client NIC down and a separate management address with a single host route. No default route appeared. The management policy check reported public-key authentication, the intended source and account, no password authentication and forwarding disabled. TCP 22 was listening. A second mount attempt reported that the media was already mounted.

The automated Windows client bound to the intended source but received a permission error during TCP connect. The guest key exchange and user authentication were never reached. Retest from the interactive Windows client, compare the complete server fingerprint with the console and confirm the remote identity and routes before accepting this path.
The workstation saved the expected server key. The automated retry failed at TCP connect. Confirm an interactive login with remote hostname and user output before claiming success.

### Host login and file access

On 26 December 2026 at 21:49:03 UTC the Windows operator used the pinned host key and a dedicated SSH key to run commands as nocops on noc06. The guest retained the lab subnet and a single management host route with IPv4 forwarding disabled. The script digest matched. This verifies the workstation path. The separate automation environment still cannot connect directly.

At 21:49:07 UTC the operator tested a temporary report owned by nocops with group nocread and mode 0640. The owner wrote the report. The group member nocviewer read it successfully but could not append. A non-member, nobody, could not read it. Both denials returned Permission denied. A byte comparison confirmed the original content was unchanged. The script removed the temporary file on exit. This was an assisted live test.

### A21 | Linux service restart

On 26 December 2026 at 21:52:37 UTC, the operator confirmed the root filesystem was ext4 with 17 GiB available and 24% used. Available memory was 1.4 GiB and swap usage was zero. The operator inspected /etc, /home, /tmp and /var/log and queried the installed cron, OpenSSH server and VMware Tools packages.

To repeat, check systemctl is-active cron and systemctl show cron -p InvocationID before and after sudo systemctl restart cron. Inspect journalctl -b -u cron --utc and reconnect over SSH to compare routes and failed units. At 21:52:41 UTC the journal recorded a clean stop and start. The invocation ID changed and the unit returned active. The new SSH session showed the same two IPv4 routes. An unset EXTRA_OPTS warning did not prevent startup. Scheduled job execution was not tested.

### A22 | Network startup investigation

The only failed unit in both samples was systemd-networkd-wait-online.service. The management session worked at sampling time. Preserve the failed state and compare the current boot journal, effective wait command, per-link requirements and startup timing before changing any interface. Root cause and service impact during boot remain open.

### Boot dependency | A22 and A23

The boot journal recorded a successful degraded-link check on enp0s17 at 21:38:11 UTC, followed by a second command requiring a routable link and DNS on that same interface. The second command timed out at 21:40:11 UTC. The network-online target was reached at about 123 seconds. The effective commands did not name the disconnected probe. Two generated network files were unreadable to the operator.

The unprivileged comparison returned success for routability alone and a timeout when DNS was added. No per-link DNS server was listed. A separate IPv4 readiness check passed on the monitor and timed out on the disconnected control. The DNS test also emitted an authentication warning. Repeat the comparison with elevated privileges before changing the boot policy. Preserve the requirement for a usable IPv4 link and test DNS separately when the service is deployed.

### Live repair | A24

At 21:58:19 UTC the privileged comparison reproduced the DNS timeout without the earlier authorisation warning. Link readiness alone succeeded. This isolated an unmet DNS requirement on the static lab interface. The operator saved the previous effective unit and state, then applied a systemd service drop-in requiring routable IPv4 on enp0s17. The default wait duration was preserved. No DNS server, gateway, forwarding rule or network interface was changed.

The unit finished at 21:58:24 UTC with exit status zero. The failed unit count fell from one to zero. A fresh SSH session confirmed both routes and active cron and wait-online units. This demonstrates live recovery. Boot timing requires a new boot ID. Review the override if the interface name or service dependencies change. To revert, remove only the lab drop-in and reload systemd. The generated DNS requirement will apply again.

### Reboot verification | A25

On 27 December at 03:24:58 UTC a pinned SSH session returned a different boot ID. The new boot journal recorded successful completion of the IPv4 readiness check in 75 ms. The network-online target was reached at 2.618 s, down from 122.730 s. These are systemd target times. The later inactive state followed successful deactivation, with exit code zero and no failed units. Cron was active, both expected routes remained, forwarding was off and no default route appeared. Host and guest clocks agreed to the displayed second at collection. The gap between boot and collection is unsuitable for incident duration calculations.

An earlier local connection attempt failed before SSH authentication. The Windows operator path succeeded. A collector access failure alone cannot establish a service outage.

### Offline staging | B01 to B05

The monitor had 1,264 MiB available memory, 17 GiB free on root, rsyslog and tcpdump. The operator could not inspect two partial cache directories. Cached Ubuntu metadata identified Zabbix 7.0.22. Python APT resolved 85 packages for PostgreSQL, Apache, PHP, monitoring and diagnostic tools after substituting bind9-dnsutils for the absent dnsutils name. The plan required 69,709,886 download bytes. No install was performed during resolution.

The Windows script policy blocked the initial fetch. Native curl and certutil preserved that policy. Some archive URLs returned HTTP 404. A dated Ubuntu snapshot supplied an Apache package matching the original APT SHA-256. Require a full manifest match before installation. These versions reflect the installer index. Check updates before any wider connectivity.

The target uses one LAN segment adapter, a separate virtual disk, UTC and an offline installer seed. Both extracted seed files matched their sources. Validate the installed guest and host key before using the monitor as an SSH jump host.

The archive supplied 60 of 85 files. The snapshot filled all 25 gaps. An independent local read of each assembled file matched both its APT hash and byte count. Total package size was 69,709,886 bytes. The bundle includes the database and web components. Guest dependency simulation and installation are separate checks.

### Offline installation checks | B05 to B09

The SVC06 console reported installation complete and showed the OpenSSH package installation. The screenshot is retained privately. Boot from the virtual disk, host key verification and a working service probe still need evidence.

On NOC06, the transferred tar file and 85 package checksums passed. The first simulation with --no-download returned an archive retrieval error. The retry used empty APT source paths for that process, disabled recommendations and omitted five optional packages. APT simulated 80 new packages, zero upgrades and zero removals. The simultaneous changes prevent attributing the error to one specific option. The existing repository configuration was preserved.

The planned web path is a loopback listener reached through a host-only SSH tunnel. Validate the API version, login form, listener addresses and fresh host readings separately before accepting the deployment.

### Installation pause | B10 and B11

At 03:38:28 UTC on 27 December, the package inventory listed Zabbix 7.0.22, but PostgreSQL was down and the HTTP request to loopback port 8086 failed. The service manager listed zero failed units. Automatic service startup had been deliberately deferred during installation. This was a provisioning issue before service acceptance.

At 03:38:49 UTC the package manager showed state T. At 03:39:13 UTC the original SSH session still contained the installer and the stopped process. The package log showed completed triggers. The cause of the stop was undetermined. Check the process identity, parent, installer directory and source arguments before resuming. Confirm completion, removal of the temporary service startup policy, database readiness and an HTTP response before closing the issue.

### Service recovery and dashboard access | B12 to B14

On 27 December 2026 at 03:40:28 UTC the operator resumed the verified package manager process with SIGCONT. PostgreSQL accepted connections and the installer loaded the schema, images and data. At 03:40:47 UTC the API returned version 7.0.22 and the login form rendered. A separate SSH check confirmed the temporary startup policy had been removed, PostgreSQL 18 was online and zero units had failed. PostgreSQL, agent, server and web ports listened on IPv4 loopback only. Apache reported a non-fatal server name warning.

At 03:41:55 UTC the guest still returned the Zabbix page title. The workstation request through the SSH tunnel failed. A separate SSH channel request returned “administratively prohibited”, consistent with the management policy blocking forwarding. The fault affected dashboard access from the workstation. These observations do not establish whether monitoring data was fresh. Check sample timestamps and an independent client transaction before declaring service impact. This assisted commissioning case does not count towards the seven fault trials.

### Direct agent checks | B15

Two passive queries to the NOC06 loopback agent at 03:44:04 and 03:44:14 UTC returned version 7.0.22 and agent.ping equal to 1. Uptime advanced from 1,442 to 1,452 seconds. One-minute CPU idle changed from 99.62% to 99.29%, available memory from 968,577,024 to 982,564,864 bytes and root free space remained 72.80%. These are spot checks. Server history, target availability and a representative baseline remain unverified.

### Restricted management channels | B16 design

The operator authorised two SSH destinations for the workstation key. The proposed policy permits local TCP forwarding to the monitoring web listener and to the service guest SSH port. It denies remote, Unix socket, X11, agent and tunnel device forwarding. The guest kernel must keep IPv4 forwarding disabled. This restriction applies to SSH forwarding requests. It does not limit network calls made by an authorised shell.

Retain the original configuration and test the candidate with sshd syntax and effective configuration checks before reload. Verify a fresh shell, rejection of a PostgreSQL channel and a frontend API response over a new connection. Validate the target host key against its console before first login.

### Dashboard path recovery | B16 to B18

The operator approved two SSH destinations. At 03:47:37 UTC on 27 December the configuration passed syntax and effective policy checks. A fresh shell succeeded after reload. The database forwarding request was denied, IPv4 forwarding remained off and no default route was added. The service guest destination is permitted by policy. Its end-to-end login still needs verification.

The first Windows test log stopped before HTTP status capture. The revised test recorded HTTP 200 and API 7.0.22 at 03:50:45 UTC. The authenticated Global view showed one available host. The CPU utilization history contained nine samples at 60-second intervals from 03:41:24 through 03:49:24 UTC. Samples at 03:41:24 and 03:42:24 bracketed the failed workstation probe at 03:41:55. A collector sample was also present at 03:47:24, before the policy change.

**Assessment.** The workstation lost access to the web interface while the monitor retained its own CPU series. This evidence covers one item on one host. It cannot establish the health of a separate DNS service. This was assisted commissioning, outside the seven controlled fault trials and the formal baseline.

**Open issues.** The initial dashboard listed 152 enabled and 12 unsupported items. Eleven involved unconfigured connector, IPMI, Java, reporting, SNMP trap or VMware components. The remaining item rejected a negative speed value from the disconnected probe adapter. A missing SNMP trapper does not test SNMP polling. The PHP frontend also displayed a deprecated null key warning and PCRE JIT allocation warnings. Capture the original messages and retest widgets after remediation. Avoid enabling unused collectors just to change the count.

### Target first boot | B19

VMware recorded a guest CD eject at 03:54:14 UTC and an Ubuntu EFI boot at 03:54:21 UTC on 27 December. At 03:54:55 UTC the monitor routed directly over the test segment, matched the expected target MAC and received three replies with 0% loss and 0.859 ms mean RTT. The first ED25519 host key request returned no key. The target console still showed network readiness in progress. The guest clock at startup appeared eleven hours ahead of the hypervisor in UTC. Use hypervisor and monitor times until the target clock is checked.

### Target identity and clock checks | B19 to B23

At 03:56:45 UTC the monitor reached the target again. The ED25519 fingerprint matched the first-boot console and was pinned before SSH authentication. A workstation session through the monitor reached svc06 with an ext4 root disk, one private network route, no gateway and forwarding disabled. SSH and cron were active. The readiness unit had failed and its effective command included a DNS requirement.

Both early readings used UTC but the guest clock was wrong. At host 03:57:32 UTC the guest showed 14:57:32 UTC. At host 10:17:19 UTC it showed 15:04:52 UTC. The measured offsets were +39,600 and +17,253 seconds. Preserve the original timestamps and use the host observations for ordering. A fixed correction across the gap would be invalid.

The target package plan required four Ubuntu packages totalling 1,789,202 bytes. Three matching files were reused and the remaining file came from the dated Ubuntu snapshot. All four matched APT size and SHA-256 metadata. The staged setup checks the target identity, clock difference and link requirements before installing a DNS-only service for the isolated test zone. DHCP and SNMP polling require separate validation.

### DNS deployment precheck | B23 and B24

At 10:23:52 UTC the monitor received both ICMP replies. UDP queries for two known records and one absent name failed with connection refused. TCP also failed. No DNS response code was available, so the absent-name test could not be counted as NXDOMAIN. SSH still worked. The target reported an inactive DNS unit, a failed network readiness unit and no installer result file. The original launcher did not preserve the privileged command status. The reason execution did not complete is unknown.

Before retrying, the operator checked that the expected result, DNS configuration and readiness override were absent. Both staged digests matched again. The revised launcher waits for local input before starting sudo and records the SSH exit status. This is a commissioning failure before a healthy baseline was established.

### DNS verification | B24 and B25

The retry completed with exit code zero. VMware time synchronisation was enabled. The measured guest offset changed from +17,252 seconds to -1 second. At 10:32:20 UTC, host and service guest clocks agreed to the displayed second. Preserve earlier timestamps as observed. This check does not establish long-term clock stability.

The elevated route-only check passed and the DNS-dependent readiness check timed out. The replacement required routable IPv4 on the isolated NIC. The unit passed immediately and no failed units remained. Persistence after restart is pending. The target DNS service listened on its private address over UDP and TCP port 53. The SNMP daemon remained disabled and no DHCP listener was observed.

| Query from monitor | Expected | Observed |
|---|---|---|
| svc06.atlas.test A over UDP | 172.29.66.20 | NOERROR, correct address |
| noc06.atlas.test A over UDP | 172.29.66.10 | NOERROR, correct address |
| missing.atlas.test A over UDP | NXDOMAIN | NXDOMAIN |
| svc06.atlas.test A over TCP | 172.29.66.20 | NOERROR, correct address |

The first passive agent check for the service name returned success and the expected address. A separate latency query took 0.295 ms. For the absent name, the success item returned zero, the record item was unsupported and the latency query still returned 0.275 ms. A fast response alone cannot establish that a record exists. Track success, answer correctness, freshness and response time separately.

The workstation API endpoint initially refused a connection while DNS checks succeeded. Reopening the existing restricted tunnel restored the version response. This was a management path interruption during commissioning. These checks do not establish a scheduled DNS history or a formal baseline.

## Telemetry commissioning

At 10:36 UTC on 27 December 2026, both guests had local routes only and IPv4 forwarding disabled. Neither telemetry socket was listening. The collector had Net-SNMP client tools and both guests had active rsyslog services. The target daemon was inactive.

The staged policy limits SNMPv3 reads to uptime, name, interface status, storage and processor metrics. The collector accepts TCP Syslog from the service guest and stores only events tagged atlas06. TCP Syslog is plaintext on this isolated segment. Use synthetic markers only. Validate a permitted OID, an excluded OID, a tagged marker and a differently tagged control before claiming collection.

### Live results on 27 December 2026

Both rsyslog configurations passed validation. The collector listened on 172.29.66.10 TCP 5514 and the SNMP agent on 172.29.66.20 UDP 161. Neither guest reported a failed systemd unit.

| UTC | Observation | Interpretation |
| --- | --- | --- |
| 10:38:38 | The target sent a startup marker. The collector retained the event with its source timestamp. | The marker describes telemetry start, not a host reboot. |
| 10:38:40 | An authenticated, encrypted SNMP read returned svc06, agent uptime 4.26 seconds and physical memory 1,681,380 KiB. The restricted description OID returned No Such Object. | The uptime agrees with the recorded service start. Numeric OIDs worked despite local missing MIB warnings. |
| 10:39:09 | Separate direct TCP and forwarded markers reached the dedicated file. The different tag was absent. | The two positive paths and one negative control support the filtering configuration. Source timestamps do not measure transit delay. |
| 10:39:12 | DNS still resolved correctly. The CPU table had no rows at agent uptime 35.54 seconds. | Missing rows do not establish zero load or an outage. |
| 10:41:14 | Both processor rows returned 1%. The root and physical memory indices were 32 and 1. | Recheck indices after rebuilds. The delayed readings are consistent with startup sampling. No cause was isolated experimentally. |

These observations establish direct collection only. Scheduled history, dashboard correlation and thresholds require further evidence.

### Scheduled DNS collection

On 27 December 2026 the API refused two login attempts. The second response grouped invalid credentials and a temporary lock. The existing authenticated web session remained usable. At 10:43:46 UTC the workstation API check also failed to connect. The guest server, agent and Apache were active, the service name resolved and three ICMP probes returned. Reopening the restricted tunnel restored the workstation version check by 10:44:01 UTC. Treat access to the console and service availability as separate signals.

Using the existing web session, I configured three one-minute passive agent items on the monitoring server with seven days of history. The target was the service guest over UDP. Two consecutive observations showed success 1 and response times of 0.77 and 0.69 ms. The first populated answer contained the expected address. The three keys run separately. A recent success does not guarantee the answer item is fresh. These observations verify commissioning only. A representative baseline is pending.

## Service and monitoring dashboard

On 27 December 2026 the collector added nine read-only SNMPv3 items, two ICMP checks and two calculated percentages to the three existing DNS items. The calculations use 100 times used blocks divided by total blocks for the same storage index. Index 32 mapped to the root filesystem and index 1 to physical memory. Check these labels again after a rebuild. The two CPU values are per processor.

From 10:54 to 10:58 UTC all 16 items returned five consecutive values with 60-second intervals per series. The [dashboard](evidence/dashboard.jpg) shows the latest completed poll per widget. The snapshot combines different seconds. At 10:56:11 UTC DNS succeeded, followed by a separate response-time measurement of 0.60 ms. ICMP was available with 0.41 ms latency. The previous processor readings were 1% each. Disk usage was 45.50% and reported memory usage including cache was 54.98%. A PHP deprecation banner was dismissed for this capture. Its cause remains open.

### Interrupted observation

A separate probe on the same collector recorded complete readings at 11:00:43 and 21:14:44 UTC with a 10 h 14 min 1 s gap. VMware recorded both guests entering suspend around 11:01:31–32 and resuming around 21:14:30–35. This explains the missing measurements. Both the target and the monitor were suspended. The first post-resume DNS query succeeded, three echo replies arrived and SNMP counters returned. No independent evidence establishes the exact duration of user impact. Exclude this run from baseline statistics and from the seven fault trials.

At 21:16:34 UTC the workstation API refused a connection while the guest services were active. Reopening the local tunnel restored the API response and dashboard. The new measurements began at 21:16:26 UTC. They use independent tools on the collector, sharing its kernel, link and power state. The first 30 minutes represent idle monitoring. The next 30 add low-volume scripted DNS lookups as a normal-use simulation. Inspect wall-clock gaps even when the sample index is consecutive.

## Alert configuration

Six AI-assisted triggers were enabled and displayed OK on refresh. Recovery requires both a false problem expression and the additional recovery condition. All thresholds are provisional. A successful save does not establish notification delivery.

| Signal | Problem | Additional recovery test | False positive to rule out |
| --- | --- | --- | --- |
| SNMP visibility | Agent uptime missing for 3 min with three successful ICMP polls and a recent reply | Uptime sample within 90 s | Collector restart or delayed polling |
| Reachability | Last three polls failed and at least three values in 4 min | Fresh successful ICMP within 90 s | ICMP filtering or a failed probe path |
| DNS | Last two lookups failed with two samples in 3 min and recent successful ICMP | Fresh successful lookup within 90 s | Bad test record or client path. Check the actual address separately |
| CPU | Either core averages above 85% over 5 min | Both 3 min averages below 75% | Startup work or too few samples |
| Root filesystem | All available 5 min readings above 85% used | Fresh reading below 80% used | Index change or stale input to the calculated item |
| Latency | Three consecutive RTTs above 20 ms | Two RTTs below 15 ms and two successful polls | Host contention or ICMP prioritisation |

A missing series has unknown health. The SNMP visibility condition can clear only when fresh uptime returns. Loss of ICMP during an open SNMP incident cannot by itself establish recovery. Verify the DNS answer from a separate client before assigning user impact. DHCP uses a reserved client on the isolated LAN; a DHCP trigger and fault trial remain pending.

### Local notification path

The only new action matches event names containing ATLAS06. Both problem and recovery operations target the local journal media type. The script accepts a fixed local destination, a state and a numeric event reference. It sends no external messages. A negative destination test was rejected. The Zabbix media test appeared in the journal as TEST 60301 at 21:27:59 UTC. This proves delivery from the test dialog. Problem and recovery delivery still require an actual trigger cycle.

### Baseline acceptance

Use the median of the central pair and nearest-rank p95 (29th sorted reading for 30 samples). A lab comparison requires 30 readings per phase, wall-clock intervals within three seconds of one minute, valid metric fields, expected DNS answers, three echo replies per observation and a completion marker. The scripted phase also checks 180 ten-second query groups. Keep rejected evidence for fault review. These criteria describe a quiet reference run and must not be used to calculate uptime by excluding unsuccessful intervals.

### Second observation interruption

The workstation-side B39 stream ended at 21:33:26 UTC on 27 December. The guests resumed on 28 December at 04:13 UTC, and the read-only check at 04:19 UTC found 23 guest sample rows including the resumed period. The trace is discontinuous and cannot satisfy the stated acceptance criteria; do not use it as an uninterrupted baseline. The private DHCP listener was active after resume; client-side validation remained pending.

### Observed commissioning baseline (checkpoint)

The original 60-minute trial remains rejected. Retain its first continuous 18 readings (21:16:26–21:33:26 UTC, 27 December; 60-second intervals) as an explicitly limited quiet commissioning reference. DNS returned the expected address on every observation, and ICMP returned 54/54 echo replies. The segment includes setup activity and is not a controlled idle/load comparison or uptime SLA.

| Signal | Minimum | Median | Nearest-rank p95 | Maximum |
| --- | ---: | ---: | ---: | ---: |
| RTT (ms) | 0.325 | 0.3825 | 0.635 | 0.635 |
| CPU 0 (%) | 1 | 1 | 1 | 1 |
| CPU 1 (%) | 1 | 1 | 1 | 1 |
| Memory used (%) | 54.976 | 55.0161 | 55.246 | 55.246 |
| Root filesystem used (%) | 45.4961 | 45.4961 | 45.4965 | 45.4965 |

The current 20 ms latency, 85% CPU and 85% filesystem warning thresholds are conservative lab starting points, not production capacity recommendations. The recorded RTT headroom is substantial. A short synthetic workload comparison can be performed separately without restarting successful observations.

### Client-side DNS and DHCP verification (C08)

The isolated namespace client had carrier UP and no default route. The DNS UDP capture shows a query and NOERROR answer for the known A record, followed by a query and NXDOMAIN response for a missing record. The known record also resolved over TCP. A separate capture shows four DHCP packets and a successful reserved lease from the target, with the correct subnet and DNS option, and no router option. The leased address was temporarily applied, used for a DNS query, then removed; the original static test address and isolated route remained. Two ICMP probes succeeded. Both captures were decoded from the guest output and verified against the guest SHA-256 digests. Wireshark protocol-field interpretation remains pending; the four packets alone are not yet a protocol-decoded DORA sequence.

AI-assisted live lab, 28 December 2026, 04:21:44–04:21:49 UTC.

### Wireshark packet interpretation (C09)

The official portable Wireshark 5.0.1 TShark dissector read the two hash-verified captures offline, with network name resolution disabled.

| DHCP frame | Option 53 | Interpretation |
| --- | --- | --- |
| 1 | Discover | Client broadcasts to locate a server. |
| 2 | Offer | Server offers the reserved address. |
| 3 | Request | Client selects the offered address and server. |
| 4 | ACK | Server confirms the address, five-minute lease and DNS server. |

No router option was supplied in the server responses (the client did request it). The DNS capture has two matching request/response pairs: NOERROR with the expected A record and NXDOMAIN (RCODE 3) for a name that does not exist. NXDOMAIN is evidence of a responding DNS service, not by itself a service outage. This is protocol-field evidence from actual frames rather than a simulated packet sequence. GUI screenshot capture is tracked separately.

### C10 | DNS outage versus loss of visibility

Two controlled live incidents ran sequentially on the same isolated target on 28 December 2026. Each fault had a bounded duration, a separate systemd recovery timer, a service restart, and a subsequent healthy interval. All timestamps below are UTC (Sydney AEDT = UTC+11). The collector remained reachable via its host-only management channel.

| Observation | DNS outage | SNMP visibility loss |
| --- | --- | --- |
| Fault injected | 04:34:07 | 04:40:37 |
| First independent failed probe | 04:34:16 | 04:40:51 |
| Zabbix problem | 04:35:11 (116) | 04:43:30 (119) |
| Detection from injection | 64 s | 173 s |
| Repair completed | 04:38:07 | 04:45:07 |
| First healthy client/telemetry probe | 04:38:18 | 04:45:08 |
| Zabbix recovery | 04:38:11 (117) | 04:45:27 (121) |
| Alert open duration | 180 s | 117 s |
| Local problem and recovery delivery | Both observed | Both observed |
| Unaffected controls | ICMP and SNMP | ICMP and known DNS answer |

Of 64 independent observations, all returned ICMP replies. Sixteen showed DNS failure with SNMP healthy; sixteen showed SNMP failure with DNS healthy; thirty-two showed all three probes healthy. The local journal matched problem/recovery references 116 and 119. The separate SQL read-only query correlated each problem with its recovery; no database settings were modified.

Both service restarts and the final regression checks passed. The client-facing DNS outage was real within the lab; SNMP visibility loss alone did not represent a DNS service interruption. There was no external or production customer impact. The automation initiated remediation; live operator acknowledgement, escalation and linked GLPI tickets remain outstanding.

- [DNS outage incident](incidents/INC06-001-dns.md)
- [Telemetry visibility incident](incidents/INC06-002-snmp.md)

### C11 | Test rule commissioning and post-recovery review

The temporary API token was used to create a loopback-restricted unsigned numeric test selector and an on-demand DHCP lease probe. Separate CPU and disk simulation triggers depend on fresh selector values; the original resource thresholds were not modified. The DHCP trigger requires two failed fresh lease observations and a successful fresh ICMP check, with recovery requiring a fresh successful lease observation. Configuration succeeded at 05:13:18 UTC; test values and alarm cycles remain pending. The temporary token was explicitly disabled after configuration.

The event detail pages showed both C10 problem and recovery actions as Sent. At 05:16:17 UTC, both incidents received a retrospective AI-assisted acknowledgement and a factual review message; no live human acknowledgement is claimed at the time of the events.

### C12 | Remaining five alarm scenarios

All five scenario triggers generated actual problem and recovery events and the matching local journal notifications. The DHCP, latency and link-down tests were live changes to the isolated target; CPU and disk were deliberately labelled simulations using real current resource telemetry behind a fresh test-selector gate. The original operational resource thresholds were unchanged. No CPU stress or disk filling was performed.

| Trial and mode | Injection (UTC) | Problem event | Repair / gate clear (UTC) | Recovery event | Key independent observation |
| --- | --- | --- | --- | --- | --- |
| DHCP (live) | 05:21:34 | 133, 05:22:11 | 05:23:24 | 134, 05:23:37 | Four fresh lease failures, eight successful DNS and ICMP probes during the interval. Reserved lease returned after restart. |
| Increased latency (live) | 05:25:10 | 135, 05:28:00 | 05:29:10 | 136, 05:31:00 | Sixteen successful probes with RTT 80.6–81.0 ms. Eight subsequent probes measured 0.335–0.589 ms. |
| Device unreachable (live link isolation) | 05:31:10 | 138, 05:34:00 | 05:35:10 | 142, 05:36:00 | Sixteen simultaneous ICMP and DNS failures; both recovered at the first subsequent probe at 05:35:22. |
| High CPU (threshold simulation) | 05:40:07 | 143, 05:40:07 | 05:41:47 | 144, 05:41:47 | Real sampled CPU values, lower gated test threshold, independent DNS and ICMP healthy. No high CPU workload claimed. |
| Low disk (threshold simulation) | 05:42:57 | 145, 05:42:57 | 05:44:37 | 146, 05:44:37 | Real root usage, lower gated test threshold, independent DNS and ICMP healthy. No actual low disk space claimed. |

Detection latency was 37, 170, 170, 0 and 0 seconds respectively at one-second timestamp precision. Alert open duration was 86, 180, 120, 100 and 100 seconds. The last probe at 05:45:47 UTC confirmed DNS and ICMP success, a fresh reserved DHCP lease and accepted selector reset to zero. All target services were active, the IP address and isolated route intact. NOC06's local journal and read-only database query correlated all five event pairs. Test mode remains off. DHCP checking was on-demand only, not a persistent scheduled monitor.

**Rollback qualification:** the named netem qdisc was removed and the measured network latency returned to its baseline range. The original implicit root qdisc was pfifo_fast; after deletion Linux selected fq_codel. This is an observed configuration drift despite successful service regression. Do not claim an exact scheduler rollback until the original effective queue discipline is restored or the difference is accepted explicitly. No host network setting was changed.

[Device reachability incident](incidents/INC06-003-device.md).

On post-review, the history filter for 04:33–05:46 UTC displayed seven resolved incidents. The five C12 events received retrospective AI-assisted acknowledgement at 05:53:36 UTC; the event detail confirmed the recorded review and sent problem/recovery messages. No live human acknowledgement is claimed.


### C13 | Limited baseline and scheduler postflight

The original 30 + 30 minute baseline design did not complete continuously because the VMs were suspended. Instead, the retained quiet segment contains 18 minute-spaced readings (27 December 21:16:26–21:33:26 UTC); the synthetic query segment contains seven complete minutes (28 December 04:26:41–04:32:41 UTC). The incomplete subsequent minute was excluded. These independent descriptive reference segments are not a controlled load comparison or an availability SLA.

| Metric | Quiet (n=18) | Synthetic query segment (n=7) |
| --- | --- | --- |
| ICMP replies | 54/54 | 21/21 |
| RTT median / nearest-rank P95 (ms) | 0.3825 / 0.635 | 0.444 / 1.054 |
| CPU core 0 / core 1 (median %) | 1 / 1 | 1 / 1 |
| Memory used (median %) | 55.0161 | 55.2491 |
| Root filesystem used (median %) | 45.4961 | 45.5035 |

All known-answer DNS checks succeeded and all 42 scripted synthetic query groups completed. The observed P95 values are below the 20 ms latency alert threshold; multiple consecutive failed samples and fresh independent controls reduce false positives. VM pause, host scheduling and stale metrics remain confounders. No real sustained load or production capacity is inferred. A longer continuous baseline is recommended before operational deployment.

On 28 December at 06:41:22 UTC, a bounded target-only postflight restored the original effective pfifo_fast queue type, three bands and priority mapping. The explicit root handle 6607 differs from the original implicit default. No global scheduler or host setting changed. Services were active; the isolated address and route remained intact. Independent regression at 06:41:25 UTC showed 3/3 ICMP replies (0.224/0.531/0.836 ms min/avg/max), the expected DNS A record, SNMP uptime and an active Zabbix server. Effective rollback passed; byte-identical implicit configuration is not claimed.

Seven resolved event rows and the device detail were independently reviewed in the live frontend; the latter showed acknowledgement and both notifications sent. A transient PHP PCRE JIT warning disappeared after page reload; no PHP security setting was changed. Raw visual evidence of seven resolved events, the device event and the post-restore recovery event was subsequently captured and hash-verified in the private evidence archive.


### C14 | Monitoring configuration recovery

A dedicated disposable trapper host was backed up, cleanly removed, and restored from the same JSON on the workstation. The pre-restore problem/recovery events were 147/148; the new configuration produced 149/150. Both cycles have sent local notifications and journal correlation. New host/item/trigger IDs were verified, and pre-restore samples and events were absent on the new IDs. The protected live host definitions retained their identifiers. A transient post-import sender/history discrepancy required a bounded post-only retry; no repeated destructive step was performed. The temporary Admin API token was explicitly disabled after verification.

[Monitoring recovery scope, SHA-256, procedure and observations](runbooks/monitoring-recovery.md).


### C15 | Service desk correlation and retrospective handover

The existing Project 03 GLPI service desk was resumed separately from the suspended Project 06 guests. Three new incident records were created with External ID matching the portfolio incident reference, actual creation time, UTC investigation timeline, business impact, RCA, remediation, prevention, proposed escalation and retrospective acknowledgement. Each was marked Solved only on the basis of the previously verified lab recovery, not an assumed user acceptance.

| GLPI ID | Incident | Category | Priority | State |
| --- | --- | --- | --- | --- |
| 16 | [INC06-001 DNS outage](incidents/INC06-001-dns.md) | Services | High (P2) | Solved |
| 17 | [INC06-002 SNMP visibility gap](incidents/INC06-002-snmp.md) | Network | Medium (P3) | Solved |
| 18 | [INC06-003 device unreachable](incidents/INC06-003-device.md) | Network | High (P2) | Solved |

The live queue showed 18 tickets (15 solved, three assigned) after creation; original 15 Project 03 scenarios were not changed. The three added tickets are cross-project incident links and do not count as additional Project 03 independent faults or fulfil its separate scenario requirements. GLPI opening timestamps were 07:05, 07:10 and 07:10 UTC on 28 December 2026; those are ticket administration times, not detection or service recovery times. SLA measurement against delayed administrative entry is not a real incident response SLA. The local GLPI administrator was the recorded requester/assignee; service owner and network owner escalation remained proposed lab roles. No external escalation, closure acceptance or distinct solution artifact is claimed; remediation is in the ticket narrative and Solved status. Full raw screenshots remain private.


### C16 | Additional assisted diagnosis

A randomized isolated exercise was staged with a 25-minute rollback timer. Preflight diagnosed an inactive aggregate PostgreSQL wrapper despite the actual PostgreSQL 18 cluster being online and accepting connections; no database restart was needed. The runtime-only, previously scoped DHCP service was re-established after target guest reboot with configuration and interface guards. The learner elected to delegate the diagnosis; this is an AI-assisted live investigation, not an independent assessment.

At 07:23:33 UTC the controlled SNMP agent stop was injected. At 07:26:34–38 UTC independent collector-originated tests showed the monitoring backend and HTTP frontend healthy, ICMP 3/3, and both DNS UDP/TCP returning the expected A record. SNMP alone timed out. On the target, snmpd was inactive/dead and UDP 161 was absent, while DNS and DHCP were active. The target journal showed the intentional service stop at the injection time. The diagnosis was established using actual service and probe evidence before consulting the assessor record. The corrective action was starting only snmpd at 07:26:43 UTC. At 07:26:46 UTC a fresh SNMP uptime was received, DNS and ICMP controls remained healthy, and UDP 161 was present. No host or unrelated project changes were made.

Zabbix Event 167 was triggered at 07:26:30 UTC and resolved automatically at 07:27:23 UTC (53 seconds). Both PROBLEM and RECOVERY notifications were shown as Sent in Event details and matched the local notification journal. The controlled fault-to-repair interval was 190 seconds; detection took 177 seconds and direct protocol regression passed at 07:26:46 UTC. Acknowledged was No; no human acknowledgement is inferred. The private Event details screenshot and retrospective log-review screenshot were archived and SHA-256 checked. Only the tested collector-originated DNS path was verified healthy; a fresh independent namespace client test was not run in C16. A disconnected workstation dashboard tunnel was a distinct management-path issue, not an outage of the guest-local frontend. No independent learner credit or production customer outcome is claimed.
