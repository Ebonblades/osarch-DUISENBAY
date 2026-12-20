# Diagnostic Transcript — Windows (`DESKTOP-N7U73G5`)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `ipconfig` | IPv4 in `10.0.2.x`, gateway `10.0.2.1` | IPv4 `10.0.2.10`, mask `255.255.255.0`, gateway `10.0.2.1` | adapter has a valid IPv4 address and gateway |
| `netsh interface show interface` | `Ethernet` Enabled and Connected | `Enabled`, `Connected`, `Dedicated`, `Ethernet` | layer 1/2 network adapter is up |
| `ipconfig /all` | DHCP IP, gateway, valid DNS servers | DHCP Yes, IP `10.0.2.10`, GW `10.0.2.1`, DHCP `10.0.2.2`, DNS `8.8.8.8` & `1.1.1.1` ([evidence/win-ipconfig-before.txt](evidence/win-ipconfig-before.txt)) | DHCP lease and configured DNS servers look healthy |
| `arp -a` | dynamic MAC for `10.0.2.1` | `10.0.2.1` (`52-54-00-12-35-00`) and `10.0.2.2` (`08-00-27-2d-82-6a`) dynamic | gateway and DHCP server resolve at layer 2 |
| `ping 10.0.2.1` | 4 replies from gateway | 4/4 replies, 0% loss, `<1ms` | gateway is reachable |
| `route print` | default route `0.0.0.0` via `10.0.2.1` | active `0.0.0.0/0` via `10.0.2.1` on `10.0.2.10` ([evidence/win-route-before.txt](evidence/win-route-before.txt)) | default route out is intact |
| `tracert 8.8.8.8` | route reaches `8.8.8.8` | hop 1 reached `dns.google [8.8.8.8]` in 76–78 ms | outbound routing works |
| `ping 8.8.8.8` | 4 replies from `8.8.8.8` | 4/4 replies, 0% loss, avg 77 ms | internet connectivity by IP works |
| `nslookup google.com` | IP addresses from `8.8.8.8` | `dns.google (8.8.8.8)` returned valid IPv6 and IPv4 (`142.251.13.x`) addresses | direct DNS queries work; if hostnames still fail, check local overrides |
| `ipconfig /all` | confirm DNS servers | same adapter config (`DNS Servers: 8.8.8.8, 1.1.1.1`) | dead end / double-check: confirmed DNS server list had not changed |
| `type C:\Windows\System32\drivers\etc\hosts` | comments only, no active overrides | 3 active entries mapping `google.com`, `www.google.com`, `microsoft.com`, `www.microsoft.com`, `github.com`, `ubuntu.com`, `overthewire.org` to `10.255.255.1` ([evidence/win-hosts-before.txt](evidence/win-hosts-before.txt)) | fault found: poisoned `hosts` file overrides redirect major domains to unreachable IP `10.255.255.1` |
| `ping <server>` | ping test target | PowerShell `ParserError`: `The '<' operator is reserved for future use` | dead end: pasted literal `<server>` placeholder into PowerShell |
| `ping google.com` | reply from real Google IP | `Pinging google.com [10.255.255.1]` — 4/4 timed out (100% loss) | confirms Windows uses `hosts` before DNS (`nslookup` bypassed `hosts`, which hid the fault at layer 6) |
| `net use` | list mapped shares or empty | `There are no entries in the list.` | no SMB drives currently mapped |
| `net view \\google.com` | list shares (if SMB server) | `System error 53: The network path was not found` | dead end: tested `net view` on `google.com` (not an SMB server, and redirected to `10.255.255.1`) |
| `netsh advfirewall show allprofiles` | `AllowOutbound` on all profiles | Domain, Private, Public all `ON`, `BlockInbound,AllowOutbound` ([evidence/win-firewall.txt](evidence/win-firewall.txt)) | firewall is normal and not blocking traffic |
| `(Get-Content C:\Windows\System32\drivers\etc\hosts) \| Where-Object { ... } \| Set-Content -Encoding ascii C:\Windows\System32\drivers\etc\hosts` | remove poisoned lines from `hosts` | `Set-Content : Access to the path 'C:\Windows\System32\drivers\etc\hosts' is denied` | obstacle: `hosts` file had read-only/system attributes set |
| `attrib C:\Windows\System32\drivers\etc\hosts` | inspect file attributes on `hosts` | showed protected attribute(s) set on `hosts` | confirmed attributes were blocking writes |
| `attrib -r -h -s C:\Windows\System32\drivers\etc\hosts` | clear read-only, hidden, and system attributes | succeeded without error | unlocked `hosts` for editing |
| `Set-Content -Force -Encoding ascii C:\Windows\System32\drivers\etc\hosts` + `type C:\Windows\System32\drivers\etc\hosts \| Tee-Object -FilePath C:\ticket3-evidence\win-hosts-after.txt` | clean `hosts` file saved | only default Microsoft comments remain ([evidence/win-hosts-after.txt](evidence/win-hosts-after.txt)) | persistent fix applied to `hosts` |
| `ipconfig /flushdns` + `ping google.com` | flush resolver cache and get replies from real Google IP | resolved to `142.251.14.113`, 4/4 replies, 0% loss, avg 87 ms | confirmed removing `hosts` overrides restored name resolution |
| `shutdown /r /t 0` + after-reboot checks (`ping 10.0.2.1`, `ping 8.8.8.8`, `ping google.com`, `net use`, `type hosts`) | all pings 0% loss; `hosts` stays clean | `10.0.2.1` (0% loss, 0 ms), `8.8.8.8` (0% loss, 78 ms), `google.com` (`142.251.13.101`, 0% loss, 86 ms), `hosts` clean ([evidence/windows-after-reboot.txt](evidence/windows-after-reboot.txt)) | fix survives reboot; Windows VM restored |
