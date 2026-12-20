# Diagnostic Transcript — Linux (`lab01-bauyrzhan`)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `ping 10.0.2.1` | reply from gateway | 10/10 replies, 0% loss, avg 1.059 ms (stopped with Ctrl+C) | gateway reachable; layers 1–3 to local router work (forgot `-c 4` flag) |
| `ping -c 410.0.2.1` | 4 replies from gateway | `ping: invalid argument: '410.0.2.1'` | dead end: typo (missing space after `4`) |
| `ping -c 4 10.0.2.1` | 4 replies from gateway | 4/4 replies, 0% loss, avg 0.715 ms | confirmed clean gateway connectivity |
| `arp -a` | local ARP table entries | `Command 'arp' not found` (`net-tools` not installed) | dead end: tried Windows/legacy `arp` command on Ubuntu |
| `sudo apt install net-tools` | install `net-tools` | hung at `0% [Connecting to kz.archive.ubuntu.com]`, aborted with Ctrl+C | dead end: tried installing a tool while network/DNS was broken; switched to built-in `ip neigh` |
| `ip neigh` | gateway MAC entry on `enp0s3` | `10.0.2.2` (`STALE`), `10.0.2.1` (`DELAY`) with valid MACs on `enp0s3` | normal neighbor cache states; layer 2 ARP to gateway and DHCP server works |
| `ping -c 4 8.8.8.8` | 4 replies from internet IP | 4/4 replies, 0% loss, avg 78.430 ms | default route and outbound IP connectivity to the internet work; fault is above layer 5 |
| `resolvectl status` | valid DNS server IP on `enp0s3` | `Current DNS Server: 10.255.255.53` on `enp0s3` | fault found: bogus/unreachable DNS server `10.255.255.53` configured on `enp0s3` |
| `cat /etc/resolv.conf` | stub `127.0.0.53` or valid DNS | `nameserver 127.0.0.53` (managed by `systemd-resolved`) | stub symlink is intact; issue is the upstream server `10.255.255.53`, not `/etc/resolv.conf` |
| `getent hosts google.com` | IP address for `google.com` | empty output | confirmed name resolution fails through the system resolver |
| `cat /etc/hosts` | standard loopback lines only | `127.0.0.1 localhost`, `127.0.1.1 lab01-bauyrzhan`, IPv6 defaults | no local host overrides; rules out `/etc/hosts` |
| `ping -c 4 google.com` | 4 replies from `google.com` | `Temporary failure in name resolution` | confirms hostname lookup fails while raw IP ping (`8.8.8.8`) succeeds |
| `smbclient -L //google.com -N` | list SMB shares (if server exists) | `Command 'smbclient' not found` | dead end: `smbclient` not installed and no separate SMB server exists in this lab |
| `sudo ufw status` | inactive or outbound allowed | `Status: inactive` | firewall is not blocking DNS or outbound traffic |
| `ss -tulpn` | local stub on port 53 and sshd | `127.0.0.53:53` and `127.0.0.54:53` listening; `10.0.2.3%enp0s3:68`; port 22 | local resolver service is healthy; fault is solely the bad upstream DNS `10.255.255.53` |
| `sudo grep -rn "10.255.255.53" /etc/netplan /etc/systemd /etc/NetworkManager` | locate offending DNS config | `/etc/netplan/00-installer-config.yaml:9: addresses: [10.255.255.53]` | identified Netplan config file as the source of the fault |
| `sudo cat /etc/netplan/00-installer-config.yaml \| tee linux-netplan-before.txt` | inspect broken Netplan YAML | `dhcp4: true`, `dhcp4-overrides: use-dns: false`, `nameservers: addresses: [10.255.255.53]` ([evidence/linux-netplan-before.txt](evidence/linux-netplan-before.txt)) | confirmed both fault lines: DHCP DNS disabled and bogus DNS server hardcoded |
| `sudo resolvectl dns enp0s3 8.8.8.8` + `getent hosts google.com` + `ping -c 4 google.com` | AAAA records and 4/4 replies from `google.com` | `2a00:1450:4001:c1f::...`; 4/4 replies from `142.251.110.139` (~86 ms) | temporary proof succeeded: bad DNS override was the root cause |
| `sudo tee /etc/netplan/00-installer-config.yaml` + `sudo netplan apply` | clean `dhcp4: true` config applied | restored `00-installer-config.yaml` ([evidence/linux-netplan-after.txt](evidence/linux-netplan-after.txt)) | persistent fix removed `use-dns: false` and `10.255.255.53` |
| `sudo reboot` + `{ ping -c 4 10.0.2.1; ping -c 4 8.8.8.8; resolvectl status; getent hosts google.com; ping -c 4 google.com; } \| tee linux-after-reboot.txt` | 0% loss on all pings; `8.8.8.8` & `1.1.1.1` DNS persists | 0% loss on `10.0.2.1` (0.827 ms), `8.8.8.8` (79.211 ms), `google.com` (`142.251.20.113`, 82.774 ms); DNS `8.8.8.8 1.1.1.1` ([evidence/linux-after-reboot.txt](evidence/linux-after-reboot.txt)) | fix survives reboot; Linux VM restored |
