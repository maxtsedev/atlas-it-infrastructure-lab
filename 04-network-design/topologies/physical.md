# Representative cabling

Use three 2911 routers, four 2960-24TT switches, four AP-PT bridges, two Server-PT hosts, five wired PCs and four wireless laptops. Use Auto cable. F23 means Fa0/23 and G1 means Gi0/1. End hosts use their Ethernet NIC. APs each serve one laptop.

From | To | Ports in order
---|---|---
D1 | A1 | F23 + F24 both / Po1
D1 | A2 | F21 both
A1 | A2 | F22 both
D1 | SYD-R1 | G1 to G0
SYD-R1 | MEL-R1 | G1 both
MEL-R1 | B1 | G0 to G1
SYD-R1 | ISP | G2 to G0
ISP | EXT | G1
D1 | SRV | F1
A1 | PC-S | F1
A1 | AP-S | F2
A2 | PC-T | F1
A2 | AP-G | F2
A2 | ADMIN | F3
B1 | PC-M | F1
B1 | AP-M | F2
B1 | AP-V | F3
B1 | OPS | F4
