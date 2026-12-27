# Hardware Standard — Pixel Steppe Studio (Variant 2)

**Client:** Pixel Steppe Studio (15 staff: 7 Web Developers, 4 Designers, 2 Project Managers, 1 Sales, 1 Founder)  
**Price Verification Date:** 2026-12-27  
**Currency:** Kazakhstani Tenge (KZT)  
**Procurement Region:** Kazakhstan  

---

## 1. Staff Workstations, Displays & OS Licenses (15 Seats)

| # | Role | Qty | Model & Key Specifications | OS | Vendor (KZ) | Unit Price (KZT) | Subtotal (KZT) | Date Checked | Source |
| :-: | :--- | :-: | :--- | :--- | :--- | ---: | ---: | :---: | :--- |
| 1 | **Web Developers** | 7 | **HUAWEI MateBook 14 (53014QLE)** — 14.2" 2.8K OLED 120 Hz, Intel Core Ultra 7 155H (16C/22T), 32 GB LPDDR5X, 1 TB NVMe SSD, Intel Arc | DOS → Ubuntu Desktop LTS (Free) | Eco-Mart.kz | 829 890 | 5 809 230 | 2026-12-27 | [Link](https://eco-mart.kz/p135079709-noutbuk-huawei-matebook.html) |
| 2 | **Designers** | 4 | **MSI Prestige 16 AI (C3MG-213KZ)** — 16" 2.8K 120 Hz, Intel Core Ultra 7 355, 32 GB RAM, 1 TB NVMe SSD | Windows 11 (Preinstalled) | Sauda24.kz | 1 237 684 | 4 950 736 | 2026-12-27 | [Link](https://sauda24.kz/products/noutbuk-msi-prestige-16-ai-c3mg-213kz-16-28k-120hz-ultra-7-355-32gb-1tb-win-11) |
| 3 | **Designer External Monitors** | 4 | **Dell UltraSharp U2724D (210-BKVB)** — 27" IPS, QHD (2560×1440), 120 Hz, color-accurate display, HDMI/DP/USB-C hub | — | Neom.kz | 226 550 | 906 200 | 2026-12-27 | [Link](https://neom.kz/catalog/computers/monitors/monitor-27-dell-ultrasharp-u2724d-210-bkvb/) |
| 4 | **PM, Sales & Founder** | 4 | **Lenovo IdeaPad Slim 5 14ABR8 (82XE004ERK)** — 14" FHD, AMD Ryzen 7 7730U, 16 GB RAM, 512 GB SSD | No OS (see #11) | Halyk Market | 226 550 | 906 200 | 2026-12-27 | [Link](https://halykmarket.kz/category/noutbuki/noutbuk-lenovo-ideapad-slim-5-14abr8-82xe004erk-14-16gb-gray) |
| 11 | **OS Licenses (PM/Sales/Founder)** | 4 | **Microsoft Windows 11 Pro** (for the 4 Lenovo IdeaPad Slim 5 units) | Windows 11 Pro | Satu.kz | 78 000 | 312 000 | 2026-12-27 | [Link](https://satu.kz/p108499083-microsoft-windows-pro.html) |

**Workstations & Licenses Subtotal:** **12 884 366 KZT**

---

## 2. On-Premises Server, Storage & Studio Network

| # | Component | Qty | Model & Key Specifications | Vendor (KZ) | Unit Price (KZT) | Subtotal (KZT) | Date Checked | Source |
| :-: | :--- | :-: | :--- | :--- | ---: | ---: | :---: | :--- |
| 5 | **Studio Server (Ubuntu Server)** | 1 | **Dell PowerEdge Tower 5U (Refurbished, 5-yr KZ warranty)** — 2× Intel Xeon E5-2620v4 (16C/32T total), 32 GB DDR4 (2×16 GB), PERC H330 RAID, iDRAC8 Enterprise, 2× 1GbE + 2× 10GbE, 2× 750 W hot-swap PSU, 8× 3.5" caddies, no drives | Satu.kz | 719 150 | 719 150 | 2026-12-27 | [Link](https://satu.kz/p128349284-server-dell-poweredge.html) |
| 6 | **Primary Server SSDs (RAID 1)** | 2 | **Gigabyte 1 TB 2.5" SATA III SSD** — Mirrored pair for Ubuntu Server OS, internal Git repositories, and Nginx staging web server *(requires 2× 2.5"-to-3.5" mounting brackets for the 3.5" bays)* | Neom.kz | 83 770 | 167 540 | 2026-12-27 | [Link](https://neom.kz/catalog/pc-accessories/ssd/nakopitel-ssd-gigabyte-1-tb-2-5-sata-iii/) |
| 7 | **Dedicated Backup Drive** | 1 | **WD Purple 2 TB (WD23PURZ)** — 3.5" SATA HDD, dedicated internal disk for automated nightly Git and Nginx configuration backups | GCC Gamers (KZ) | 68 817.68 | 68 817.68 | 2026-12-27 | [Link](https://gccgamers.com/kz/product/wd-purple-2tb-wd23purz) |
| 8 | **Office Gigabit Switch** | 1 | **TP-Link TL-SG1024D** — 24-port Gigabit Ethernet switch (connects 15 staff desks + server + router with 7 spare ports) | WiFi.kz | 62 678 | 62 678 | 2026-12-27 | [Link](https://wifi.kz/catalog/l2-kommutatory/kommutator-tp-link-tl-sg1024d/) |
| 9 | **Office Router / Firewall** | 1 | **MikroTik RB5009UG+S+IN** — Gigabit/2.5GbE/SFP+ router with VLAN and VPN support to isolate internal Git traffic from client-facing staging access | WiFi.kz | 105 900 | 105 900 | 2026-12-27 | [Link](https://wifi.kz/catalog/10-gbps/marshrutizator-mikrotik-rb5009ug-s-in/) |
| 10 | **Server & Network UPS** | 1 | **APC Easy UPS SRV RM 1000VA (230V)** — Online double-conversion UPS (800 W), protects the Dell PowerEdge server, switch, and router against power outages | WiFi.kz | 206 526 | 206 526 | 2026-12-27 | [Link](https://wifi.kz/catalog/ibp-ups/istochnik-bespereboynogo-pitaniya-apc-easy-ups-srv-rm-1000va-230v/) |

**Infrastructure Subtotal:** **1 330 611.68 KZT**

---

## 3. Total Capital Expenditure (CapEx) Summary

| Category | Total (KZT) |
| :--- | ---: |
| Staff Workstations, Monitors & Windows Licenses (15 seats) | 12 884 366.00 |
| On-Premises Server, Storage & Network Infrastructure | 1 330 611.68 |
| **Grand Total Initial CapEx** | **14 214 977.68 KZT** |

---

## 4. Role Justification & Lifecycle Policy

- **Web Developers (7× HUAWEI MateBook 14, 32 GB / 1 TB, DOS → Ubuntu):** Replaces unstandardized personal laptops. 32 GB RAM handles local Docker containers, Node/Python runtimes, and IDEs without bottlenecks; purchasing DOS units eliminates 7 Windows license fees while standardizing developers on Linux.
- **Designers (4× MSI Prestige 16 AI + 4× Dell UltraSharp U2724D):** Designers remain on Windows 11 (preinstalled) for Adobe Creative Cloud and Figma workflows. Pairing 32 GB workstations with 27" QHD IPS UltraSharp monitors ensures accurate color reproduction for client web mockups.
- **PM, Sales & Founder (4× Lenovo IdeaPad Slim 5 + Windows 11 Pro):** Mid-range 16 GB / 512 GB portable laptops demonstrate cost discipline—providing reliable multitasking for project management, client calls, and Microsoft Office without paying for workstation-tier hardware.
- **Refurbished Dell PowerEdge Tower 5U:** Provides enterprise reliability (dual hot-swap PSUs, PERC H330 hardware RAID, iDRAC8 remote management, 5-year local warranty) at a fraction of the cost of a new server, while running significantly quieter in a small office than a 1U rack chassis.
- **Storage & Power Protection:** Two 1 TB SSDs in **RAID 1** protect active Git repositories and staging web sites against single-drive failure; the separate **2 TB WD Purple** drive isolates nightly automated backups; the **APC 1000VA (800 W)** online UPS prevents filesystem and Git corruption during power drops.
- **Refresh Cycle:** 4 years for staff laptops and monitors; 5 years for server and network hardware (matching the server's 5-year vendor warranty).
