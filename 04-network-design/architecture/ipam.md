# Address and port budget

Design only. The [roster](../../01-active-directory/scripts/employees.csv) has 35 Sydney and 15 Melbourne staff. Triple each office to 105 and 45. Allow one wired and one wireless staff address per person, plus 40 and 20 concurrent guests. Static counts include future devices. The first usable address is the router. Dynamic networks reserve offsets 2–9 for infrastructure including APs. Last usable excludes broadcast.

Site | VLAN | Network | Mask | Gateway | Allocation | Demand / available
---|---|---|---|---|---|---
SYD | 10 Staff | 10.84.16.0/24 | 255.255.255.0 | 10.84.16.1 | DHCP 10.84.16.10 – 10.84.16.254 | 210 / 245
SYD | 20 Guest | 10.84.17.0/26 | 255.255.255.192 | 10.84.17.1 | DHCP 10.84.17.10 – 10.84.17.62 | 40 / 53
SYD | 30 Server | 10.84.17.64/27 | 255.255.255.224 | 10.84.17.65 | Static 10.84.17.66 – 10.84.17.94 | 12 / 29
SYD | 40 Management | 10.84.17.96/27 | 255.255.255.224 | 10.84.17.97 | Static 10.84.17.98 – 10.84.17.126 | 16 / 29
MEL | 10 Staff | 10.84.32.0/25 | 255.255.255.128 | 10.84.32.1 | DHCP 10.84.32.10 – 10.84.32.126 | 90 / 117
MEL | 20 Guest | 10.84.32.128/27 | 255.255.255.224 | 10.84.32.129 | DHCP 10.84.32.138 – 10.84.32.158 | 20 / 21
MEL | 40 Management | 10.84.32.160/28 | 255.255.255.240 | 10.84.32.161 | Static 10.84.32.162 – 10.84.32.174 | 8 / 13

A /25 has only 126 usable hosts. Sydney needs 210 staff leases, so use /24 with 245 leases after reservations. Melbourne has 117 staff leases. At two devices each, review before adding employee 59 in Melbourne. Hold 10.84.18.0/24 for a future DMZ and 10.84.33.0/24 for branch growth. Neither is routed today.

SYD-R1 G0/1 10.84.0.1/30 to MEL-R1 G0/1 .2. SYD-R1 G0/2 198.51.100.1/30 to ISP G0/0 .2. ISP G0/1 203.0.113.1/24 to outside DNS/HTTP .10. No DHCP on transit, management, server or outside networks. SYD-R1 owns all four dynamic pools. Only Melbourne relays. Keep the isolated Project 01 LAN 10.77.10.0/24 unchanged.

## Physical capacity

Budget one desk port per employee plus two APs, two printers and one server at HQ, two APs and one printer at branch. Allow 20% spare demand rounded up. Count 20 usable edge ports per 24-port access switch after reserving four for links. No desk ports on the distribution switch.

Site | Today | Growth | Access switches now → later
---|---|---|---
Sydney | ceil(40 × 1.2) = 48 | ceil(110 × 1.2) = 132 | 3 → 7
Melbourne | ceil(18 × 1.2) = 22 | ceil(48 × 1.2) = 58 | 2 → 3

The simulator uses representative endpoints and two HQ access switches plus one branch switch. For deployment budget two uplink ports per access switch, 14 HQ and 6 branch distribution ports plus router handoffs. Add branch distribution and a second distribution chassis per site before claiming chassis redundancy. Size PoE, RF coverage and uplink bandwidth from surveys and utilisation. Port counts alone cannot establish throughput.
