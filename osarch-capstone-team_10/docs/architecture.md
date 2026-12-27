# System Architecture — Pixel Steppe Studio (Variant 2)

**Team:** `osarch-capstone-team_10`  
**Client:** Pixel Steppe Studio (15 staff: 7 Web Developers, 4 Designers, 2 Project Managers, 1 Sales, 1 Founder)  
**Last Updated:** 2026-12-27  

## 1. Virtual Lab Topology

```text
                Studio Local LAN (192.168.3.0/24 — VirtualBox Bridged Adapter)
     +----------------------------------------------------------------------------------+
     |                                                                                  |
     |                                                                                  |
+----+------------------------------------+      +--------------------------------------+----+
| Windows Node (Staff Workstation)        |      | Linux Node (Studio Server)                |
| OS: Windows 11 Guest                    |      | OS: Ubuntu Server Guest                   |
| IP: 192.168.3.41                        |<---->| IP: 192.168.3.40                          |
| Network: VirtualBox Bridged Adapter     | Ping | Network: VirtualBox Bridged Adapter       |
|                                         | SSH  |                                           |
| Responsibilities:                       | HTTP | Responsibilities:                         |
| - PowerShell onboarding (onboard.ps1)   |      | - Bash onboarding (onboard.sh)            |
| - Local users, role groups, NTFS ACLs   |      | - Multi-node inventory (inventory.sh)     |
| - OpenSSH Server for cross-node sync    |      | - Internal Git server (Variant 2)         |
| - Designer / staff client endpoint      |      | - Nginx staging web server (Variant 2)    |
|                                         |      | - Nightly automated backups (Milestone 3) |
+-----------------------------------------+      +-------------------------------------------+
