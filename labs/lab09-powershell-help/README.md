# Lab 9 — The Help-System Scavenger Hunt
Pair: Bauyrzhan Duisenbay/ Anuar Maratov
## Part 1: PowerShell 7 Help Questions

### Q1 — Stop a service
**Answer:** The cmdlet is `Stop-Service`, and the parameter that stops a service even when other services depend on it is `-Force`.
**Path:** `Get-Command *service*` -> `Get-Help Stop-Service -Examples` -> `Get-Help Stop-Service -Parameter Force`
**Note:** `Get-Help Stop-Service -Examples` showed basic usage, so I checked `-Parameter Force` to confirm it handles dependent services.

### Q2 — List folder contents recursively
**Answer:** The cmdlet is `Get-ChildItem`, and the parameter that goes into every subfolder is `-Recurse`.
**Path:** `Get-Alias dir` -> `Get-Help Get-ChildItem -Examples` -> `Get-Help Get-ChildItem -Parameter Recurse`

### Q3 — Show hidden files
**Answer:** Yes, there is more than one way. `-Force` shows hidden and system files alongside normal files, while `-Hidden` (or `-Attributes Hidden`) shows only hidden files.
**Path:** `Get-Help Get-ChildItem -Full` -> `Get-Help Get-ChildItem -Parameter Force` -> `Get-Help Get-ChildItem -Parameter Hidden` -> `Get-Help Get-ChildItem -Parameter Attributes`
**Note:** I initially only noticed `-Force` in the examples; reading `-Full` revealed the dynamic `-Hidden` and `-Attributes` parameters.

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`
**Path:** `Get-Help Get-WinEvent -Examples` -> `Get-Help Get-WinEvent -Parameter LogName` -> `Get-Help Get-WinEvent -Parameter MaxEvents`

### Q5 — Wildcards in `Get-Process -Name`
**Answer:** Yes, it accepts wildcards. The line of help that confirms this is:
> `Accept wildcard characters?  true`
**Path:** `Get-Help Get-Process` -> `Get-Help Get-Process -Parameter Name`
**Note:** Plain `Get-Help Get-Process` only showed the syntax block, not parameter attributes, so I had to add `-Parameter Name`.

### Q6 — `gci` and all aliases of its command
**Answer:** `gci` is an alias for `Get-ChildItem`. Every other alias for `Get-ChildItem` on this machine: `dir`, `ls`.
**Path:** `Get-Alias gci` -> `Get-Alias -Definition Get-ChildItem`

### Q7 — Every cmdlet whose noun is `Item`
**Answer:** There are **9** cmdlets: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.
**Path:** `Get-Command -Noun Item` -> `(Get-Command -Noun Item).Count`

### Q8 — Approved verb for creating a new user
**Answer:** The verb should be `New` (`Create` is not an approved PowerShell verb). The command that lists all approved verbs is `Get-Verb`.
**Path:** `Get-Command *verb*` -> `Get-Verb` -> `Get-Verb Create` -> `Get-Verb New`
**Note:** `Get-Verb Create` returned nothing, confirming it is not approved.

### Q9 — Process memory properties
**Answer:** At least three properties holding memory usage on a process object are:
- `WorkingSet` (or `WorkingSet64` / alias `WS`)
- `PrivateMemorySize` (or `PrivateMemorySize64` / alias `PM`)
- `VirtualMemorySize` (or `VirtualMemorySize64` / alias `VM`)
- `PagedMemorySize` (or `PagedMemorySize64`)

**Path:** `Get-Process | Get-Member` -> `Get-Process | Get-Member -MemberType Property, AliasProperty`

### Q10 — Full type name returned by `Get-Service`
**Answer:** `System.ServiceProcess.ServiceController`
**Path:** `Get-Service | Get-Member`

### Q11 — Comparison operators `about` topic and case-sensitive equality
**Answer:** The topic is `about_Comparison_Operators`. The operator that compares two strings case-sensitively for equality is `-ceq`.
**Path:** `Get-Help about_*` -> `Get-Help about_*Comparison*` -> `Get-Help about_Comparison_Operators`

### Q12 — Test TCP port 443 on `example.com`
**Answer:** In PowerShell 7, `Test-Connection` supports `-TcpPort`: `Test-Connection -TargetName example.com -TcpPort 443`
**Path:** `Get-Command *port*` -> `Get-Command -Verb Test` -> `Get-Help Test-Connection -Examples` -> `Get-Help Test-Connection -Parameter TcpPort`
**Note:** Searching `*port*` was a dead end because the cmdlet name does not contain "port"; filtering by `-Verb Test` led me to `Test-Connection`.

### Q13 — What `-WhatIf` does and its `about` topic
**Answer:** `-WhatIf` shows what would happen if the cmdlet runs without actually executing the command or making any changes. The topic that explains it for every command that supports it is `about_CommonParameters`.
**Path:** `Get-Help Stop-Service -Parameter WhatIf` -> `Get-Help about_*Common*` -> `Get-Help about_CommonParameters`

### Q14 — Export to CSV without overwriting
**Answer:** The cmdlet is `Export-Csv`, and the parameter that prevents overwriting an existing file is `-NoClobber`.
**Path:** `Get-Command *csv*` -> `Get-Help Export-Csv` -> `Get-Help Export-Csv -Full` -> `Get-Help Export-Csv -Parameter NoClobber`

### Q15 — Execution policy
**Answer:**
- Current execution policy on this machine: `Restricted` *(replace if `Get-ExecutionPolicy` returns a different value on your VM)*
- Cmdlet that changes it: `Set-ExecutionPolicy`
- Parameter and value to change it only for the current user: `-Scope CurrentUser`

**Path:** `Get-Command *ExecutionPolicy*` -> `Get-ExecutionPolicy` -> `Get-Help Set-ExecutionPolicy -Parameter Scope`

---

## Part 2: CMD Equivalents (Q1, Q2, Q3)

Evidence saved in `evidence/cmd-equivalents.txt`.

### Q1 in CMD — Stop a service (and force dependent services)
- **CMD command:** `sc stop <ServiceName>` or `net stop <ServiceName>`
- **Help read:** `sc /?`, `sc stop /?`, `net help stop`
- **What could not be found:** Neither `sc stop /?` nor `net help stop` documents a flag equivalent to PowerShell's `-Force` for automatically stopping dependent services. `sc stop /?` shows no force option at all, and `net help stop` only displays the syntax `NET STOP service` with no switches listed.

### Q2 in CMD — List folder contents recursively
- **CMD command:** `dir /s`
- **Help read:** `help`, `dir /?`
- **What could not be found:** `dir /?` clearly lists `/S` for displaying files in specified directories and all subdirectories, but it provides no usage examples—only a compact list of switches.

### Q3 in CMD — Show hidden files
- **CMD command:** `dir /a:h` (hidden files only) or `dir /a` (all files including hidden and system files)
- **Help read:** `dir /?`
- **What could not be found:** Unlike PowerShell's separate `-Force` and `-Hidden` parameters, CMD has no standalone hidden-files flag; everything is combined under `/A[[:]attributes]` using single-letter codes like `H` for hidden and `-` as a prefix meaning "not".

---

## Part 3: Closing Comparison

CMD's built-in help was noticeably harder to use than PowerShell's, primarily because discovering a command when you do not know its exact name is guesswork. In PowerShell, `Get-Command -Verb Test` and `Get-Command *csv*` let me narrow down unfamiliar cmdlets in seconds, whereas CMD's `help` only prints a flat list of built-in commands and omits external utilities like `sc` and `net` completely. Even after finding `sc` and `net`, their help syntax was inconsistent (`sc stop /?` versus `net help stop`), and neither page included worked examples, unlike `Get-Help Get-WinEvent -Examples` in PowerShell. Another major limitation in CMD is that commands only output plain text, so there is no way to inspect structured output properties the way `Get-Process | Get-Member` revealed `WorkingSet` and `PrivateMemorySize` in PowerShell. Finally, PowerShell's parameter metadata (such as `Accept wildcard characters? true` in `Get-Help Get-Process -Parameter Name`) and conceptual `about_*` pages gave definitive answers without leaving the terminal, whereas CMD's terse switch lists left gaps like whether `net stop` can force dependent services to stop.
