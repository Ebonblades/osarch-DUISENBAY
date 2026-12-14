# Lab 8 — Bandit 0–12, and my first bash script

Pair: Maratov Anuar / Duisenbay Bauyrzhan · Date: 2026-12-14

## Levels

| Level | Command | Reasoning |
|---|---|---|
| 0 → 1 | `ls; cat readme` | The level page says the password is in a file called readme in the home directory; ls showed it and cat printed it. |
| 1 → 2 | `cat ./-` | The file is called `-`, and `cat -` would read standard input, so I used the path `./-` to make it a file name. |
| 2 → 3 | `cat ./--spaces\ in\ this\ filename--` | The name has spaces and starts with dashes, so I escaped the spaces and added `./` so the shell keeps it as one name and cat does not read it as an option. |
| 3 → 4 | `ls -a inhere`, then `cat inhere/<name>` | The goal says the file is hidden; hidden files start with a dot and plain ls does not show them, so I used ls -a to find it and then read it. |
| 4 → 5 | `file ./inhere/*`, then `cat ./inhere/<name>` | Only one file is human-readable, and `file` reports the type of each file's content, so I printed only the one marked ASCII text. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable` | The file is described by size and permissions, not by name, so find with a size in bytes and the negation of executable returned the single match. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The goal gives owner, group and size and says the file is somewhere on the server, so I searched from the root and hid permission errors with 2>/dev/null. |
| 7 → 8 | `grep millionth data.txt` | data.txt is far too long to read by eye, and the goal names the word next to the password, so grep prints exactly that line. |
| 8 → 9 | `sort data.txt \| uniq -u` | uniq only compares neighbouring lines, so sort puts equal lines together first, and -u keeps only the line that occurs once. |
| 9 → 10 | `strings data.txt \| grep '=='` | The file is mostly binary, so strings extracts the readable text and grep keeps the lines with several equals signs, where the password follows. |
| 10 → 11 | `base64 -d data.txt` | The goal says the data is base64 encoded, and base64 with -d decodes it back to readable text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | The letters are rotated by 13 (ROT13), and since the alphabet has 26 letters the same shift undoes it, which tr does by mapping each letter to the one 13 places away. |
| 12 → 13 | `cd "$(mktemp -d)"`, `cp ~/data.txt .`, `xxd -r data.txt > cur`, then repeat `file cur` with `gzip -dc`, `bzip2 -dc` or `tar xf` | My home folder is read-only, so I worked in a temporary folder; xxd -r turned the hexdump back into binary data, and after each step file told me which compression was used so I could apply the matching tool until only text was left. |

## The script

`scripts/bandit.sh` takes one argument, the level number, and connects to `bandit<level>@bandit.labs.overthewire.org` on port 2220. It replaces the `ssh banditN@bandit.labs.overthewire.org -p 2220` command that I typed at every level, where only the user name changed. It has three checks: exactly one argument was given, the argument is a number (a regular expression for digits only), and the number is not above 34. A failed check prints a message to standard error and exits with code 1. All variables are quoted, there is no password in the script, and SSH asks for the password itself. Call it with `./scripts/bandit.sh 5`.

## What did not work the first time

On level 12 I ran `cat` on the file right after the first decompression and got unreadable binary characters, because the data was still compressed. After that I ran `file` after every step and only used `cat` when it reported ASCII text. At the start I also copied a password by hand from a screenshot and SSH refused it; copying it straight from the terminal fixed that.

## Evidence

- evidence/script-run-level-5.txt — the script connecting as bandit5
- evidence/script-run-no-argument.txt — the refusal and its exit code
- evidence/shellcheck-clean.txt — ShellCheck with no findings
