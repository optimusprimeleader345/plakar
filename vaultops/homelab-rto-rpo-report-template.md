# VaultOps — Home-Lab Infrastructure & Measured RTO/RPO Report

> **Honesty Rule:** Record **only** numbers you actually measure on your own VM/hypervisor lab. Leave fields blank until executed.

## 1. Lab Setup Checklist (VirtualBox or Proxmox + Linux VM)

| Component | Your Actual Configuration (Fill In) |
| :--- | :--- |
| **Host Machine** | `PENDING` *(CPU, RAM, SSD/NVMe, OS)* |
| **Hypervisor** | `PENDING` *(e.g., VirtualBox 7.x or Proxmox VE 8.x)* |
| **Target Linux VM** | `PENDING` *(e.g., Ubuntu 24.04 LTS Server, 2 vCPU, 4 GiB RAM, 40 GiB disk)* |
| **Hypervisor Networking** | `PENDING` *(e.g., NAT / Host-Only / Internal Network — note whether isolated)* |
| **Plakar Version** | `PENDING` *(output of `plakar version`)* |
| **Backup Store Target** | `PENDING` *(e.g., local second virtual disk, SMB/NFS share, or Docker `plakar-server`)* |
| **Test Dataset** | `PENDING` *(total size in MiB/GiB, total file count, mix of text/binaries/configs)* |

---

## 2. Step-by-Step Measurement Commands (Run Inside Linux VM)

```sh
# 1. Record environment & dataset size
uname -a
du -sh /srv/test-data
find /srv/test-data -type f | wc -l

# 2. Generate SHA-256 baseline manifest
(cd /srv/test-data && find . -type f | sort | xargs sha256sum > /tmp/baseline.sha256)

# 3. Create encrypted Kloset store (use 80-bit+ entropy passphrase)
export PLAKAR_PASSPHRASE="$(openssl rand -hex 24)"
plakar at /mnt/backup/kloset create

# 4. Measure FIRST (cold) backup duration
time plakar at /mnt/backup/kloset backup -no-progress /srv/test-data

# 5. Modify ~5% of files & measure INCREMENTAL backup (dedup test)
time plakar at /mnt/backup/kloset backup -no-progress /srv/test-data

# 6. Measure independent integrity check (`plakar check`)
time plakar at /mnt/backup/kloset check

# 7. Simulate disaster: record incident time, restore to clean directory & measure RTO
mkdir -p /tmp/restore-clean
SNAP_ID="$(plakar at /mnt/backup/kloset ls | awk 'NR==1 {print $2}')"
time plakar at /mnt/backup/kloset restore -to /tmp/restore-clean "${SNAP_ID}"

# 8. Verify byte-for-byte restoration
(cd /tmp/restore-clean && sha256sum -c /tmp/baseline.sha256 | tail -n 5)

# 9. Measure actual repository size on disk (for dedup/compression ratio)
du -sh /mnt/backup/kloset

# 10. Optional: record systemd sandboxing score if using vaultops/systemd/
systemd-analyze security plakar-backup.service | tail -n 1
```

---

## 3. Measured Results Table (`PENDING` — Fill Only With Real Outputs)

| Metric | Measured Value | Notes / Command Output |
| :--- | :---: | :--- |
| **Source Dataset Size / File Count** | `PENDING` | `du -sh` / `find \| wc -l` |
| **Cold Backup Wall-Clock Time** | `PENDING` | `time plakar backup` |
| **Incremental Backup Wall-Clock Time** | `PENDING` | After modifying ~5% of files |
| **On-Disk Kloset Store Size (2 snapshots)** | `PENDING` | `du -sh /mnt/backup/kloset` |
| **Integrity Check Time (`plakar check`)** | `PENDING` | Exit code: `PENDING` |
| **Measured RTO** *(disaster → verified restore)* | `PENDING` | Includes `restore` + `sha256sum -c` |
| **Observed RPO** *(incident time − latest snapshot)* | `PENDING` | e.g., `24 hr` with daily timer |
| **SHA-256 Restore Verification** | `PENDING` | `PASS` / `FAIL` (files matched / total) |
| **Tamper Detection Drill (`dr-drill.sh`)** | `PENDING` | Did `check` reject flipped packfile? |
| **`systemd-analyze security` Score** | `PENDING` | Lower is more hardened (0.0–10.0) |

## 4. Bottlenecks Observed & Lessons Learned
- `PENDING — e.g., virtual disk I/O throughput, memory usage, cold vs warm cache difference, errors encountered and how fixed.`

## 5. Truthful Resume Bullet Template
> *"Built a Linux VM backup/DR home lab ([VirtualBox/Proxmox], Ubuntu) using Plakar; measured **[X s/min] RTO** and **[Y hr] RPO** restoring **[Z MiB/GiB across N files]** with 100% SHA-256 match and verified tamper detection via `plakar check`."*
