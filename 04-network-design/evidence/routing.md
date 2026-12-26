# Intersite routing | Packet Tracer 9.2.0.0470

25 December 2026, 18:33–18:36 UTC+11. AI-assisted simulation. Three 2911 routers returned [OK] after write memory. The working file was saved separately from the switching baseline. SYD-R1 Gi0/0.10 was up/up with 2001:DB8:84:10::1. An interface address alone does not prove IPv6 reachability.

## Convergence observations

1. Both routers initially reported 2WAY/DROTHER and empty OSPF route output. B1 to D1 returned 0/5. The broadcast WAN interface showed Hello 10, Dead 40 and Wait 40. No configuration was changed to force convergence.
2. Sydney saw 2.2.2.2 FULL/DR and Melbourne saw 1.1.1.1 FULL/BDR. Immediately after this, the OSPF route filter still returned no entries. B1 to D1 returned 3/5 and the reverse returned 4/5 during the next sampling window.
3. On the next check, Sydney listed the three Melbourne LANs via 10.84.0.2. Melbourne listed all four Sydney LANs via 10.84.0.1 plus O*E2 0.0.0.0/0 [110/1] via the same next hop. All seven internal routes had metric 2 and administrative distance 110. Repeated management probes returned 5/5 in each direction.

The observations establish the order of events. They do not isolate the cause of every lost echo. Check the forwarding path in addition to adjacency before declaring recovery.

## Outside control

B1 pinged the simulated ISP interface 203.0.113.1. The first sample returned 4/5, the second 5/5. SYD-R1 showed ICMP inside local 10.84.32.162 translated to inside global 198.51.100.1 with destination 203.0.113.1. This is a management-originated ICMP test. External HTTP from a staff client is a separate check.
