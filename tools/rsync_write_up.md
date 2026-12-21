# rsync

**Category:** Linux / File Synchronization

**Scenario:** *You copy the same 20 GB every day and 19.9 GB of it has not changed.*

## The Problem

When backing up or deploying large directories using standard copy tools like `cp` or `scp`, the entire payload is transferred every single time—even if only a tiny fraction of the data has changed.

If you copy a **20 GB** directory every day where only **100 MB** actually changes:

* **Naive copy (`scp` / `cp`):** Transfers **20 GB/day** (**600 GB/month**).

* **Delta sync (`rsync`):** Transfers **0.1 GB/day** (**3 GB/month**).

That is a **99.5% reduction** in wasted bandwidth and disk I/O.

## What is `rsync`?

`rsync` (Remote Sync) is a fast, versatile command-line utility for synchronizing files and directories locally or across a network (typically over SSH). Originally created by Andrew Tridgell and Paul Mackerras in 1996, it comes pre-installed or readily available on nearly all Linux distributions.

### How It Works: The Delta-Transfer Algorithm

Instead of blindly overwriting files, `rsync` compares the source and destination:

1. **Quick Check:** By default, it skips any file that has the same size and last-modified timestamp.

2. **Rolling Checksums:** For modified files, the receiver splits the existing file into fixed-size blocks and sends their checksums to the sender.

3. **Delta Transfer:** The sender scans its version of the file using a rolling checksum window and sends **only the changed bytes** needed to reconstruct the updated file.

## Comparison: `rsync` vs. `scp` vs. `cp`

| Capability | `rsync` | `scp` | `cp` | 
| ----- | ----- | ----- | ----- | 
| **Transfer Scope** | Local, SSH, Daemon | Local, SSH | Local only | 
| **Repeat Runs** | Changed blocks only | Full file resend | Full file copy | 
| **Resume Interrupted** | Yes (`-P`) | No | No | 
| **Exact Mirroring** | Yes (`--delete`) | No | No | 
| **Compression** | Zlib, Zstd, LZ4 (`-z`) | SSH flag only | No | 

## Essential Flags

* `-a` (**Archive**): Recursive copy that preserves symlinks, permissions, timestamps, group, and owner.

* `-v` (**Verbose**): Prints the files being transferred.

* `-h` (**Human-readable**): Outputs sizes in KB, MB, GB instead of raw bytes.

* `-z` (**Compress**): Compresses file data during transfer to save network bandwidth.

* `-P` (**Partial + Progress**): Shows a live progress bar and keeps partially transferred files so interrupted transfers can resume.

* `-n` (`--dry-run`): Simulates the command without making any actual changes.

## Common Commands

### 1. Local Incremental Backup

```
rsync -avh /data/ /backup/

```

### 2. Remote Sync Over SSH (with compression and resume)

```
rsync -avzP /data/ user@host:/backup/

```

### 3. Exact Mirroring (Safe Dry-Run First)

The `--delete` flag removes files from the destination that no longer exist in the source. Always test with `-n` first:

```
# Preview what will be copied or deleted
rsync -avn --delete /data/ /backup/

# Run for real once verified
rsync -av --delete /data/ /backup/

```

### 4. Automating with `cron`

Run a nightly sync at 2:00 AM:

```
0 2 * * * rsync -az --delete /data/ user@host:/backup/

```

## Common Pitfall: The Trailing Slash (`/`)

In `rsync`, a trailing slash on the **source** directory changes what gets copied:

* **With trailing slash (`src/`):** Copies the *contents* of `src` into `dest/`.

  ```
  rsync -a src/ dest/
  # Result: dest/file.txt
  
  ```

* **Without trailing slash (`src`):** Copies the `src` *directory itself* into `dest/`.

  ```
  rsync -a src dest/
  # Result: dest/src/file.txt
  
  ```

## References

* [rsync Official Documentation](https://rsync.samba.org/)

* `man rsync` on Linux