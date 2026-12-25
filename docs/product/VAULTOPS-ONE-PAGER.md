# VaultOps — Executive Product One-Pager

> **Zero-trust, verifiable, air-gap-capable backup & disaster recovery built on [Plakar](https://github.com/PlakarKorp/plakar) and [Kloset](https://github.com/PlakarKorp/kloset).**

| Field | Summary |
| :--- | :--- |
| **Document Type** | Product One-Pager (Executive Brief) |
| **Engine Baseline** | Plakar `v1.1.4` (`main: v1.2.0-devel`) · Go `1.26.10` · ISC License |
| **Full Specification** | [`VAULTOPS-PRD.md`](./VAULTOPS-PRD.md) |
| **Operational Labs** | [`vaultops/`](../../vaultops/) — Linux `systemd`, Docker TLS Lab, Air-Gapped Runbook, AWS S3 WORM IaC, DR Drill |
| **Attribution** | Core engine, Kloset store & Feb 2025 crypto audit are upstream **PlakarKorp/plakar**; VaultOps layers product specs, PM rubrics, hardening labs, AWS IaC, and air-gapped DR workflows. |

---

## 1. The Problem

Modern backup stacks still fail in the ways that hurt most during a real incident:
- **Unverified backups ("Schrödinger's backup"):** Teams discover silent corruption or missing blocks only during an outage because verification requires expensive full restores.
- **Ransomware & untrusted storage exposure:** Plaintext cloud buckets or delete-enabled credentials let a single compromised host destroy both production and backups.
- **Air-gapped fragility:** Regulated and high-security environments cannot rely on cloud control planes, phone-home agents, or always-online package registries.
- **High RTO & memory overhead:** Legacy `tar`/`rsync` or heavy daemon stacks take hours to restore millions of small files and exhaust RAM on constrained hosts.

## 2. The Solution

**VaultOps** pairs Plakar's immutable, content-addressed **Kloset** engine with hardened operational blueprints across **Linux, Docker, AWS S3 (WORM), and air-gapped cold vaults**:
- **Zero-trust client-side encryption** (Argon2id `256 MiB`, AES-256-KW, AES-256-GCM-SIV, keyed BLAKE3 — [independently audited](../../docs/audit/2025-02-cryptography.md)).
- **Immutable & air-gap-ready** via self-contained `.ptar` archives (`plakar ptar`), offline `plakar check`, and zero mandatory cloud dependencies.
- **Append-only blast-radius reduction** via `plakar server` (no `-allow-delete` → HTTP `403`/`409`) and AWS S3 **Object Lock + IAM Deny-Delete** policies.
- **Safe automation across OS & AI surfaces** via sandboxed `systemd` timers, non-root `cap_drop: ALL` containers, dry-run retention defaults, and opt-in-only MCP write gates.

## 3. Target Users

1. **SRE / Platform Engineers:** Need fast, scriptable 3-2-1 backups (`local` → `AWS S3` → `air-gapped vault`) with predictable RAM/RTO ceilings.
2. **Security & Compliance Leads:** Require audited crypto, immutable WORM retention, signed plugins, TLS-only transport, and auditable DR drills.
3. **Air-Gapped / Regulated Operators:** Operate disconnected networks where offline verification, `.ptar` media transfers, and zero telemetry are mandatory.

## 4. Proof Points & Key Metrics

**North Star Metric:** *Verified Restorable Snapshots per Active Store* (snapshots backed up **and** passing `plakar check` within 30 days).

| Verified Engine Benchmark (1M-Item Korpus, `v1.0.6` → `v1.1.3` — [CHANGELOG](../../CHANGELOG.md)) | Change |
| :--- | :---: |
| **Restore Duration** (`~60 min` → `~3 min`) | **−95%** |
| **Backup Duration** (`~3 min` → `~2 min`) | **−33%** |
| **Peak RAM (Restore / Sync / Backup / Check)** | **−40% to −66%** |
| **Default On-Disk Cache (1M items: `~4 GiB` → `~1.8 GiB`)** | **−55%** |

| Operational Gate | Target | Artifact |
| :--- | :--- | :--- |
| **Active Tamper Detection** | Flipping packfile bytes causes `plakar check` non-zero exit | [`vaultops/dr-drill.sh`](../../vaultops/dr-drill.sh) |
| **Ransomware Resistance** | Backup IAM identity has **explicit Deny** on `s3:Delete*` + WORM Object Lock | [`vaultops/aws/`](../../vaultops/aws/) |
| **Air-Gapped Recovery** | Zero outbound network required to verify or restore `.ptar` cold vault | [`vaultops/airgap-runbook.md`](../../vaultops/airgap-runbook.md) |
| **Container & Host Least Privilege** | Non-root, `cap_drop: ALL`, `read_only`, `ProtectSystem=strict`, env-only secrets | [`vaultops/docker-compose.yml`](../../vaultops/docker-compose.yml) · [`vaultops/systemd/`](../../vaultops/systemd/) |

## 5. Key Tradeoffs & Explicit Non-Goals

- **No built-in scheduler daemon** → Delegates scheduling to Linux `systemd` timers / `cron` to shrink the runtime blast radius.
- **No key escrow / backdoor recovery** → Preserves zero-trust guarantees; passphrase loss is irrecoverable by design, mitigated by split-custody procedures.
- **Dry-run by default** → `prune` and MCP delete tools refuse destructive action unless explicitly opted in.

## 6. Document & Lab Map

- **Full PRD & PM Rubrics:** [`docs/product/VAULTOPS-PRD.md`](./VAULTOPS-PRD.md)
- **Air-Gapped Cold-Vault Runbook:** [`vaultops/airgap-runbook.md`](../../vaultops/airgap-runbook.md)
- **AWS S3 WORM + IAM Least-Privilege IaC:** [`vaultops/aws/README.md`](../../vaultops/aws/README.md)
- **Docker Compose Hardened Lab:** [`vaultops/docker-compose.yml`](../../vaultops/docker-compose.yml)
- **Linux `systemd` Hardened Timers:** [`vaultops/systemd/`](../../vaultops/systemd/)
- **Networking, TLS & Firewall Runbook:** [`vaultops/networking-tls-lab.md`](../../vaultops/networking-tls-lab.md)
