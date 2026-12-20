# Ticket 3 — The intern cannot see the shared folder

**Partners:** Bauyrzhan Duisenbay (Both), Anuar Maratov (Both)

## 1. What was asked
> From: Madina S. (Accounts) — Subject: internet not working on the new machines
> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed
- **What the message tells us:** "My machine is fine" rules out a network-wide outage, and "It was working on Friday" indicates that local configuration changed on the two new machines over the weekend.
- **What it gets wrong:** "The internet is broken" is inaccurate—both VMs still had active network adapters, valid DHCP leases on `10.0.2.0/24`, working default routes via `10.0.2.1`, and `0%` packet loss to `8.8.8.8`. What actually broke was name resolution on both machines (from two different local faults).
- **What was missing:** The message did not identify which operating systems or hostnames were affected, what exact error appeared, what changed since Friday, or the IP address/UNC path of the shared folder server.
- **What we assumed:** Because no dedicated SMB server or share path was provided, we treated restoring local gateway reachability, outbound IP reachability (`8.8.8.8`), and working domain name resolution (`google.com`) that persists after a reboot as the completion target.

## 3. What I did
- **Ubuntu Linux (`lab01-bauyrzhan`):** Working bottom-up, `ping -c 4 10.0.2.1`, `ip neigh`, and `ping -c 4 8.8.8.8` all succeeded, while `getent hosts google.com` returned empty output and `ping -c 4 google.com` failed with `Temporary failure in name resolution`. `resolvectl status` revealed the bogus DNS server `10.255.255.53` on `enp0s3` (with clean `/etc/hosts`, active `127.0.0.53:53` stub in `ss -tulpn`, and inactive `ufw`), and `grep` traced the root cause to `/etc/netplan/00-installer-config.yaml`, which set `dhcp4-overrides: use-dns: false` and hardcoded `nameservers: addresses: [10.255.255.53]`. We proved the cause temporarily with `sudo resolvectl dns enp0s3 8.8.8.8` (`getent hosts` and `ping -c 4 google.com` immediately succeeded), then applied the persistent fix by restoring `/etc/netplan/00-installer-config.yaml` to `dhcp4: true` and running `sudo netplan apply`. After rebooting, `10.0.2.1` (0.827 ms), `8.8.8.8` (79.211 ms), `resolvectl status` (`8.8.8.8` and `1.1.1.1`), `getent hosts google.com`, and `ping -c 4 google.com` (`142.251.20.113`, 0% loss) all passed. See [transcript-linux.md](transcript-linux.md).
- **Windows (`DESKTOP-N7U73G5`):** Checking bottom-up, `netsh interface show interface`, `ipconfig /all` (IP `10.0.2.10`, gateway `10.0.2.1`, DNS `8.8.8.8` and `1.1.1.1`), `arp -a`, `ping 10.0.2.1`, `route print`, `tracert 8.8.8.8`, `ping 8.8.8.8`, `nslookup google.com`, and `netsh advfirewall show allprofiles` all looked healthy, yet `ping google.com` tried `10.255.255.1` and suffered 100% packet loss. Inspecting `C:\Windows\System32\drivers\etc\hosts` exposed the root cause: three injected entries under `# local cache` redirecting `google.com`, `www.google.com`, `microsoft.com`, `www.microsoft.com`, `github.com`, `ubuntu.com`, and `overthewire.org` to `10.255.255.1`. Initial edits failed with `Access is denied`, so we checked attributes with `attrib`, cleared them with `attrib -r -h -s`, removed the poisoned lines, and ran `ipconfig /flushdns`, immediately restoring `ping google.com` (`142.251.14.113`, 0% loss). After rebooting, `10.0.2.1` (0 ms), `8.8.8.8` (78 ms), `google.com` (`142.251.13.101`, 0% loss), and a clean `hosts` file all held. See [transcript-windows.md](transcript-windows.md).
- **Integrity of fixes:** Neither VM's VirtualBox network mode nor firewall configuration was changed or disabled to work around the faults.
- **Which shell made the fault easier to find:** `bash` on Linux made the fault easier to isolate in a single step because `resolvectl status` directly exposed the broken DNS server (`10.255.255.53`) alongside the active interface and default-route scope. On Windows, `nslookup google.com` queried `8.8.8.8` directly and bypassed the `hosts` file, hiding the local override until we inspected `C:\Windows\System32\drivers\etc\hosts` and contrasted `nslookup` against `ping google.com`.

## 4. Evidence
*Note: Pre-fault Step 0 baselines (`linux-before-fault.txt` and `windows-before-fault.txt`) were not saved before running the fault scripts; evidence starts from the post-fault diagnostic outputs.*

- `evidence/linux-netplan-before.txt` — broken `/etc/netplan/00-installer-config.yaml` with `use-dns: false` and `10.255.255.53`.
- `evidence/linux-netplan-after.txt` — repaired `/etc/netplan/00-installer-config.yaml` restored to `dhcp4: true`.
- `evidence/linux-after-reboot.txt` — post-reboot Ubuntu verification (`10.0.2.1`, `8.8.8.8`, `resolvectl status`, `getent hosts`, `google.com`).
- `evidence/win-ipconfig-before.txt` — `ipconfig /all` proving valid DHCP lease and DNS server settings (`8.8.8.8`, `1.1.1.1`).
- `evidence/win-route-before.txt` — `route print` proving an intact default route via `10.0.2.1`.
- `evidence/win-hosts-before.txt` — poisoned `hosts` file containing the three `10.255.255.1` override lines.
- `evidence/win-hosts-after.txt` — cleaned `hosts` file after removing the overrides.
- `evidence/win-firewall.txt` — `netsh advfirewall show allprofiles` proving outbound traffic was allowed on all profiles.
- `evidence/windows-after-reboot.txt` — post-reboot Windows verification (`10.0.2.1`, `8.8.8.8`, `google.com`, `net use`, and clean `hosts`).

## 5. What I would do differently
First, I missed saving the pre-fault baselines (`linux-before-fault.txt` and `windows-before-fault.txt`) before injecting the fault scripts; next time I would verify and redirect baseline ping outputs on both VMs before running any fault script. On Linux, trying `arp -a` and then running `sudo apt install net-tools` while DNS was broken cost the most time waiting on `kz.archive.ubuntu.com`, and running `smbclient` without checking whether it was installed was another dead end. On Windows, pasting the literal `<server>` placeholder into PowerShell triggered a redirection error, and running `net view \\google.com` wasted a step after `hosts` had already explained the failure. Next time, I would stick to built-in Linux tools (`ip addr`, `ip route`, `ip neigh`, `resolvectl status`) without attempting `apt` while offline, test `ping google.com` right alongside `nslookup google.com`, and check `hosts` attributes with `attrib` before editing system files.
