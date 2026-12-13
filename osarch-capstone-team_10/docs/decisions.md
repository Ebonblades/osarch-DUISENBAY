# Architectural Decision Records

## ADR-001: [Decision Title]
* **Considered:** [Per-VM NAT, VirtualBox NAT Network, Host-Only Adapter, Bridged Adapter]
* **Chose:** [Bridged Adapter on the local LAN subnet (with Promiscuous Mode set to Allow All when wireless frame filtering affects Bridged packets)]
* **Why:** [Places the Linux server and VMs directly on the studio's local LAN so all 15 staff members (7 web developers, 4 designers, 2 project managers, 1 sales, and founder Arman T.) can reach SSH, the internal Git server, and the staging web server directly without manual VirtualBox port-forwarding rules, while allowing direct bidirectional ping between VMs.]
* **Cost:** [Relies on local LAN addressing/DHCP leases (which may change on reboot unless reserved or set statically), requires verifying host/guest firewalls and Wi-Fi AP isolation, and does not provide external client access outside the studio without a routable/public or tunneled endpoint.]

## ADR-002: [Decision Title]
* **Considered:** [Pointing git remote at a subfolder path, nesting osarch-capstone-team_10 with an inner .git directory inside a parent labs repository, creating a standalone GitHub repository, or manually uploading files into the target folder of the existing GitHub labs repository]
* **Chose:** [osarch-capstone-team_10 locally and manually upload its milestone files (README.md, docs/architecture.md, docs/decisions.md, scripts/, runbooks/, and evidence/bidirectional-ping.txt) into the target folder of the existing GitHub labs repository]
* **Why:** [Repository not found and embedded-repository errors when the parent labs repository is only on GitHub and not cloned locally, while keeping local files and verification evidence intact.]
* **Cost:** [GitHub's web upload ignores .git directories and empty folders (requiring a placeholder file in any empty directory) and requires manual re-upload for changes unless the parent labs repository is cloned locally later.]
