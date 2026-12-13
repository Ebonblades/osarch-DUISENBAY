# Architecture Overview

## Machines & Network
* **Windows Node:** [Windows guest / 192.168.3.41 / Bridged Adapter]
* **Linux Node:** [Linux server guest / 192.168.3.40 / Bridged Adapter]
* **Why This Network:** [Bridged Adapter places the VMs and Linux server directly on the studio's local LAN subnet so every workstation (developers, designers, PMs, sales, and founder) can reach the internal Git server and staging web server directly without manual VirtualBox port-forwarding rules, while supporting direct VM-to-VM bidirectional ping and SSH verification.]
