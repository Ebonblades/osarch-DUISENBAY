---

### `docs/decisions.md`

```markdown
# Architectural Decision Log — Pixel Steppe Studio (Variant 2)

## ADR-001: VirtualBox Bridged Adapter for Studio LAN Connectivity
- **Considered:** Per-VM NAT, VirtualBox NAT Network, Host-Only Adapter, Bridged Adapter.
- **Chose:** Bridged Adapter on the local LAN subnet (with Promiscuous Mode set to Allow All when wireless frame filtering affects bridged packets).
- **Why:** Places the Linux server (`192.168.3.40`) and Windows node (`192.168.3.41`) directly on the studio's local LAN so all 15 staff members (7 web developers, 4 designers, 2 project managers, 1 sales, and founder Arman T.) can reach SSH, the internal Git server, and the staging web server directly without manual VirtualBox port-forwarding rules, while allowing direct bidirectional ping between VMs.
- **Cost:** Relies on local LAN DHCP leases (which can change across networks or reboots unless reserved or set statically), requires verifying host/guest firewalls and Wi-Fi AP isolation, and does not provide external client access outside the studio without a routable endpoint or tunnel.

## ADR-002: Repository Hosting and Milestone Upload Workflow
- **Considered:** Pointing `git remote` at a subfolder path, nesting `osarch-capstone-team_10` with an inner `.git` directory inside a parent labs repository, creating a standalone GitHub repository, or keeping `osarch-capstone-team_10` locally and manually uploading milestone files into the target folder of the existing GitHub labs repository.
- **Chose:** Maintain `osarch-capstone-team_10` locally and upload milestone files (`README.md`, `BUILD-LOG.md`, `docs/`, `scripts/`, `runbooks/`, and `evidence/`) to the target repository on GitHub.
- **Why:** Avoids "Repository not found" and embedded-repository (nested `.git`) errors when the parent repository is not cloned locally, while keeping local scripts and verification evidence intact.
- **Cost:** GitHub's web upload ignores `.git` directories and empty folders (requiring a placeholder file in empty directories) and attributes commits only to the uploader unless teammates clone and push directly via Git.

## ADR-003: Dual-Shell Idempotent Employee Onboarding over OpenSSH
- **Considered:** Manual account creation via GUI/CLI on each node, Ansible orchestration from a separate control host, or paired native Bash and PowerShell scripts communicating over OpenSSH.
- **Chose:** Paired native scripts (`scripts/bash/onboard.sh` on `192.168.3.40` and `scripts/powershell/onboard.ps1` on `192.168.3.41`) using OpenSSH key authentication, Base64 password handoff, and a `--local-only` / `-LocalOnly` recursion guard.
- **Why:** Satisfies the dual-shell requirement with zero third-party agent overhead, maps directly to Pixel Steppe Studio's five roles (`developers`, `designers`, `pm`, `sales`, `management`), automatically adds `developers` to the Linux `git` group, applies locale-independent Windows NTFS ACLs via SIDs, and checks existing state so running the command twice changes nothing.
- **Cost:** Requires OpenSSH Server on Windows 11, bidirectional SSH key distribution, passwordless `sudo` for the Linux provisioning account, and runtime environment-variable overrides if Bridged DHCP IPs change.

## ADR-004: Unified Multi-Node Hardware and OS Inventory
- **Considered:** Manual spreadsheet tracking, third-party monitoring agents (Zabbix/Prometheus), or a Bash collector combining local Linux utilities with remote Windows CIM queries over SSH.
- **Chose:** `scripts/bash/inventory.sh` executed from the always-on Ubuntu Server (`192.168.3.40`), collecting Linux CPU/RAM/disk/OS via `lscpu`, `/proc/meminfo`, `df -Pk`, and `/etc/os-release` alongside remote PowerShell `Get-CimInstance` queries from Windows (`192.168.3.41`) into `evidence/inventory.csv`.
- **Why:** Produces a single repeatable, locale-safe CSV (using `LC_ALL=C`, `InvariantCulture`, consistent GiB units, and atomic file replacement) without installing monitoring agents on staff machines.
- **Cost:** Requires SSH reachability to each Windows node during collection and manual updates to the target list when new physical machines are added.

## ADR-005: Tiered Hardware Standard in KZT for Pixel Steppe Studio
- **Considered:** Uniform budget laptops for all 15 staff with a new entry-level server, cloud-only hosting with BYOD laptops, or role-tiered workstations paired with a refurbished enterprise tower server sourced from Kazakhstani vendors.
- **Chose:** Role-tiered hardware documented in `docs/hardware-standard.md` (7× HUAWEI MateBook 14 DOS→Ubuntu for developers, 4× MSI Prestige 16 AI + Dell UltraSharp U2724D monitors for Windows designers, 4× Lenovo IdeaPad Slim 5 + Windows 11 Pro for PM/Sales/Founder, plus a refurbished Dell PowerEdge Tower 5U with 2× 1 TB SATA SSDs in RAID 1, 1× 2 TB WD Purple backup drive, TP-Link 24-port Gigabit switch, MikroTik RB5009 router, and APC 1000VA online UPS).
- **Why:** Replaces unstandardized BYOD hardware, allocates 32 GB RAM and color-accurate displays where developers and designers need performance while keeping PM/Sales/Founder units mid-range, saves 7 Windows licenses by standardizing developers on Ubuntu, and delivers enterprise server reliability (dual hot-swap PSUs, PERC H330 hardware RAID, iDRAC8, 5-year KZ warranty) quieter and cheaper than a new rack server.
- **Cost:** ~14.2M KZT upfront CapEx, requires 2.5"-to-3.5" mounting brackets for the two SATA SSDs in the 3.5" server bays, and relies on a refurbished server chassis rather than current-generation silicon.

## ADR-006: Internal Git Server and Staging Web Server Architecture (Variant 2 Requirement)
- **Considered:** Third-party SaaS Git (GitHub/GitLab Cloud), self-hosted GitLab CE on Ubuntu Server, or a lightweight internal Git server (bare SSH Git or Gitea) alongside Nginx on `192.168.3.40`.
- **Chose:** Lightweight internal Git over SSH (backed by the Linux `git` group managed by `onboard.sh`) paired with Nginx virtual hosts on the Ubuntu Server node (`192.168.3.40`), reachable from every desk over the studio LAN.
- **Why:** Eliminates sharing source code via zip archives in Telegram, centralizes version control on studio hardware, and serves client preview sites with minimal RAM overhead compared to GitLab CE's 4+ GB requirement.
- **Cost:** Requires maintaining Nginx server blocks and Git repository permissions on Ubuntu Server (to be documented in Milestone 3 runbooks).

## ADR-007: Resolving Unmentioned Client Gaps — Backups and Access Isolation
- **Considered:** Deploying Git and staging with no automated backups and flat LAN access, versus adding automated nightly backups and role/network isolation.
- **Chose:** Restrict internal Git access to the `developers`/`git` group on the studio LAN only, separate client staging previews using Nginx authentication and MikroTik VLAN segmentation, and schedule automated nightly backups of Git repositories and Nginx configs to the dedicated 2 TB backup drive with logs (implemented in Milestone 3).
- **Why:** The client brief did not mention backups or security boundaries; consolidating all 7 developers' code onto one server creates a single point of failure, and exposing staging previews on the same host without isolation risks exposing internal source code or other clients' unreleased sites.
- **Cost:** Adds hardware cost for the 2 TB backup disk, APC UPS, and MikroTik RB5009 router, plus ongoing backup verification and restore testing.
