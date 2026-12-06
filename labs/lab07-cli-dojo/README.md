# Lab 7 — CLI dojo

Pair: Duisenbay Bauyrzhan + <partner name or Solo>
Started: 09:19
Finished: <HH:MM>

| # | Challenge | Command | Time |
|---|---|---|---|
| 1 | Print the full path of the folder you are in | `cd` | `09:28 AM` |
| 2 | Create `C:\dojo\a\b\c` with one command | `mkdir C:\dojo\a\b\c` | `09:24 AM` |
| 3 | Write today's date into `C:\dojo\info.txt` | `date /t > C:\dojo\info.txt` | `09:29 AM` |
| 4 | Add the computer name to the end of that file, then print the file | `hostname >> C:\dojo\info.txt && type C:\dojo\info.txt` | `09:54 AM` |
| 5 | Print your home folder and computer name from environment variables | `echo %USERPROFILE% %COMPUTERNAME%` | `09:54 AM` |
| 6 | List every `.exe` in `C:\Windows\System32` whose name starts with `net` | `dir C:\Windows\System32\net*.exe` | `09:55 AM` |
| 7 | Count the `.dll` files in `System32` — one number on the screen | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | `09:58 AM` |
| 8 | Show only your IPv4 address and default gateway lines | `ipconfig \| findstr /i "IPv4 Gateway"` | `10:02 AM` |
| 9 | Show the MAC address of your network adapter | `getmac` | `10:04 AM` |
| 10 | Ping your default gateway exactly two times | `ping -n 2 10.0.2.1` | `10:06 AM` |
| 11 | Find the IP address of `ubuntu.com` and which DNS server answered | `nslookup ubuntu.com` | `10:09 AM` |
| 12 | Show the route to `8.8.8.8` without name lookups | `tracert -d 8.8.8.8` | `10:12 AM` |
| 13 | Show which PID is listening on port 135 | `netstat -ano \| findstr :135` | `10:13 AM` |
| 14 | Turn that PID into a program name — one command | `tasklist /fi "PID eq 1068"` | `10:16 AM` |
| 15 | Start Notepad, then end it from the command line | `start notepad && taskkill /im notepad.exe /f` | `10:18 AM` |
| 16 | List every `svchost.exe` with the services running inside it | `tasklist /svc /fi "imagename eq svchost.exe"` | `10:19` |
| 17 | List the files in `C:\Windows\Logs` (and below) changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d +11/29/2026` | `10:27 AM` |
| 18 | Show when this machine last booted — one line only (Administrator) | `systeminfo \| findstr /i "Boot Time"` | `10:30 AM` |
| 19 | Mirror `C:\dojo` to `C:\dojo-copy`, skip `*.txt` files, and write a log file | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:C:\dojo-robocopy.log` | `10:39 AM` |
| 20 | Check the protected system files without repairing them (Administrator) | `sfc /verifyonly` | `<HH:MM>` |

## Read the help
- **17:** `forfiles /?` — `/p` sets the starting directory, `/s` searches subdirectories recursively, and `/d +<date>` selects files with a last-modified date greater than or equal to the specified date.
- **19:** `robocopy /?` — `/mir` mirrors a directory tree (equivalent to `/e` plus `/purge`), `/xf *.txt` excludes files matching `*.txt`, and `/log:<file>` redirects output status to a log file.

## Five hardest
`evidence/output-for-five-hardest.txt` — redirected output of challenges `<#1>, <#2>, <#3>, <#4>, <#5>`.

## Challenge 20 result
- `<Write what the final output line of sfc /verifyonly means, e.g., "Windows Resource Protection did not find any integrity violations" means all protected OS files were verified and match their valid cached copies.>`

## What did not work the first time
- Scan did not work the first time as there was a process already running

## AI use
Used Gemini to verify CMD command syntax and help switches prior to executing the commands in the Windows VM.