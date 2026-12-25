# Product Requirements Document (PRD): VaultOps

**Encrypted, Verifiable, Cloud-Ready & Air-Gap-Capable Backup and Disaster Recovery**

| Metadata | Value |
| :--- | :--- |
| **Status** | Active Portfolio Specification (`v1.0`) |
| **Executive Summary** | [`VAULTOPS-ONE-PAGER.md`](./VAULTOPS-ONE-PAGER.md) |
| **Core Engine** | [Plakar](https://github.com/PlakarKorp/plakar) `v1.1.4` (`main: v1.2.0-devel`) + [Kloset](https://github.com/PlakarKorp/kloset) |
| **Operating Contexts** | Linux hosts · Hardened Docker · AWS S3 (WORM) · Air-gapped cold vaults |
| **Security Baseline** | [Feb 2025 Crypto Audit](../audit/2025-02-cryptography.md) · [Threat Model](../../.oss-scanner/threat_model.md) |
| **Attribution** | Upstream engine/audit belong to **PlakarKorp/plakar** (ISC). Product specs, rubrics, hardening configs, AWS IaC, air-gapped SOP, and DR drill are authored in **VaultOps**. |

---

## 1. Context & Problem Statement

Organizations running mixed workloads across Linux servers, Docker containers, AWS S3, and disconnected/air-gapped networks face five recurring failure modes in backup & recovery:

1. **Silent backup failure & corruption** — backups run green until a real outage reveals unreadable archives or broken restore paths.
2. **Ransomware & credential blast radius** — writable/delete-capable backup credentials let attackers wipe cloud snapshots alongside primary infrastructure.
3. **Hostile / untrusted storage risk** — storing backups on public cloud object storage exposes sensitive data and metadata without client-side encryption.
4. **Air-gapped operability gaps** — many tools require continuous internet access, vendor SaaS control planes, or online registries to verify and restore backups.
5. **Operational bloat & slow RTO** — daemon-heavy solutions crash with OOM errors or take hours to restore high-file-count trees.

## 2. Vision & Guiding Principle

> **Vision:** Deliver verifiable, zero-trust, ransomware-resistant backups that work identically across Linux, containers, AWS S3, and fully disconnected air-gapped environments.

> **Core Invariant** ([`AGENTS.md`](../../AGENTS.md)): *"Data loss is the failure that matters: prefer refusing to act over acting on a guess."*

## 3. Target Personas & Jobs-to-be-Done (JTBD)

| Persona | Environment | Job-to-be-Done | Key Constraint |
| :--- | :--- | :--- | :--- |
| **SRE / Platform Engineer** | Linux, Docker, AWS | Automate 3-2-1 encrypted backups (`local` → `AWS S3` → `offline`) with fast, proven restores | Minimal host overhead, no fragile daemon |
| **Security / Compliance Lead** | Regulated / Cloud | Prove encryption at rest/in transit, least-privilege IAM, WORM immutability & signed binaries | Zero plaintext exposure, auditable controls |
| **Air-Gapped Vault Operator** | Disconnected / Cold Site | Export, verify, transport, and restore backups across isolated zones with zero internet | No SaaS dependency, chain-of-custody hashes |
| **AI-Assisted Operator** | Incident Response | Inspect snapshots and run integrity checks via MCP without risking deletion | Read-only by default, explicit write gates |

## 4. Goals & Explicit Non-Goals

### Goals
- **G1 — Verifiable Integrity:** Every backup can be independently verified (`plakar check`) without restoring plaintext files.
- **G2 — Ransomware & Tamper Resistance:** Append-only `plakar server` defaults + AWS S3 Object Lock (WORM) + IAM explicit-deny on deletes.
- **G3 — Air-Gapped Completeness:** Core backup, `.ptar` archival, verification, plugin building, and restore run fully offline.
- **G4 — Least-Privilege Infrastructure:** Sandboxed Linux `systemd` units, non-root `cap_drop: ALL` containers, TLS + constant-time Bearer auth, env-only secrets.
- **G5 — Predictable Performance:** Sub-5-minute backup and restore on 1M-item trees with bounded RAM (`< 2 GiB`).

### Non-Goals
- **NG1 — No built-in scheduler daemon:** Scheduling belongs to `systemd` timers / `cron`.
- **NG2 — No passphrase escrow / backdoor:** Zero-trust means lost passphrases cannot be recovered by the vendor.
- **NG3 — No storage engine fork:** Kloset snapshot/B-tree/packfile internals stay in upstream `PlakarKorp/kloset`.
- **NG4 — No silent destructive actions:** `prune`, `rm`, and MCP write tools never mutate data without explicit opt-in flags.

## 5. Operating Modes (Including Air-Gapped)

| Mode | Connectivity | Storage Target | Artifact / Runbook |
| :--- | :--- | :--- | :--- |
| **Local Hardened Host** | Offline or LAN | Local encrypted Kloset store | [`vaultops/systemd/`](../../vaultops/systemd/) |
| **Containerized Store Server** | Private Docker bridge (`172.28.0.0/24`) | TLS + Bearer-auth append-only `plakar server` | [`vaultops/docker-compose.yml`](../../vaultops/docker-compose.yml) |
| **Cloud Offsite (AWS 3-2-1)** | Outbound HTTPS `443` only | AWS S3 + KMS + Object Lock (WORM) + IAM Deny-Delete | [`vaultops/aws/`](../../vaultops/aws/) |
| **Air-Gapped Cold Vault** | **Zero network** (physical media transfer) | Offline Kloset + self-contained `.ptar` archives | [`vaultops/airgap-runbook.md`](../../vaultops/airgap-runbook.md) |

## 6. Functional Requirements (MoSCoW)

| ID | Requirement | Surface / Module | Priority | Status |
| :--- | :--- | :--- | :---: | :---: |
| **FR-1** | Initialize encrypted Kloset stores enforcing `>= 80`-bit passphrase entropy | `subcommands/create/` | Must | Shipped |
| **FR-2** | Deduplicated, compressed, encrypted backups (incl. multi-dir) | `subcommands/backup/`, `cached/` | Must | Shipped |
| **FR-3** | Cryptographic integrity verification without restoring files | `subcommands/check/` | Must | Shipped |
| **FR-4** | Safe subpath restore strictly confined inside `-to DIR` | `subcommands/restore/` | Must | Shipped |
| **FR-5** | Append-only HTTP/TLS store server (`409` overwrite / `403` delete) | `server/httpd/`, `subcommands/server/` | Must | Shipped |
| **FR-6** | Self-contained `.ptar` cold-vault archive export for air-gapped transfer | `subcommands/ptar/` | Must | Shipped |
| **FR-7** | Automated tamper-detection & clean-room restore DR drill | `vaultops/dr-drill.sh` | Must | Authored |
| **FR-8** | Hardened Linux `systemd` backup/verify units with persistent timers | `vaultops/systemd/` | Should | Authored |
| **FR-9** | Hardened multi-container Docker Compose lab on isolated bridge net | `vaultops/docker-compose.yml` | Should | Authored |
| **FR-10** | AWS S3 WORM + KMS + least-privilege IAM Terraform & policy JSON | `vaultops/aws/` | Should | Authored |
| **FR-11** | Signed `.ptar` plugin packages verified offline via Signify | `plugins/`, `signify/` | Should | Shipped |
| **FR-12** | Air-gapped zone transfer, custody manifest & recovery SOP | `vaultops/airgap-runbook.md` | Should | Authored |
| **FR-13** | Read-first MCP server with explicit opt-in write/delete gates | `subcommands/mcp/` | Could | Shipped (Beta) |
| **FR-14** | Multi-source snapshots spanning independent origins | `backup` + `kloset` | Could | In Progress |

## 7. Non-Functional Requirements (NFRs)

| Category | Requirement | Target / Control |
| :--- | :--- | :--- |
| **Cryptography** | Client-side zero-trust AEAD + KDF + keyed MAC | Argon2id (`256 MiB`, t=4, p=1), AES-256-KW, AES-256-GCM-SIV, keyed BLAKE3 |
| **Transport** | Encrypted in transit with constant-time auth | TLS `1.2/1.3`, `subtle.ConstantTimeCompare`, `ReadHeaderTimeout: 10s`, `MaxHeaderBytes: 64 KiB` |
| **Ransomware Defense** | Immutable cloud & server backups | S3 Object Lock (WORM), IAM explicit `Deny` on deletes, no `-allow-delete` flag |
| **Data Safety** | Fail-closed error handling | Zero `panic` outside `main`/`init`; dry-run defaults on destructive commands |
| **Performance** | Korpus 1M-item scale | `<= 3 min` backup, `<= 3 min` restore, `< 1.5 GiB` backup RAM |
| **Air-Gap Support** | Zero external runtime dependency | Works with no DNS, no internet, no `plakar.io` login (`pkg build` from source) |

## 8. Key User Stories & Acceptance Criteria

1. **US-1 (Ransomware-Resistant AWS Offsite):** *As an SRE, I want production backups pushed to AWS S3 using an IAM role that cannot delete historical backups.*
   - **AC:** `s3:PutObject` succeeds for the scoped prefix; `s3:DeleteObject` and `s3:BypassGovernanceRetention` return `AccessDenied`; public access is blocked; HTTP (non-TLS) requests are denied.
2. **US-2 (Air-Gapped Cold-Vault Recovery):** *As a regulated operator, I want to export snapshots to a `.ptar` archive and restore them on an offline machine with zero internet.*
   - **AC:** `plakar ptar -o vault.ptar -k <store>` produces a single encrypted archive; SHA-256 manifest matches on arrival; `plakar check` and `plakar restore -to <dir>` pass on an air-gapped host.
3. **US-3 (Tamper / Bit-Rot Proof):** *As a security lead, I want proof that corrupted backup blocks fail verification.*
   - **AC:** Flipping bytes in a copied packfile causes `plakar check` to exit non-zero (`vaultops/dr-drill.sh`).
4. **US-4 (Linux Least-Privilege Scheduling):** *As a Linux admin, I want automated daily backups and weekly checks without exposing passphrases in `ps`.*
   - **AC:** `systemd` timers invoke oneshot services reading `0600` `EnvironmentFile=`; `ProtectSystem=strict`, `NoNewPrivileges=true`, and empty `CapabilityBoundingSet=` are active.

## 9. Product Decisions & Tradeoff Log

| Decision | Chosen Option | Alternative Rejected | Rationale |
| :--- | :--- | :--- | :--- |
| **Scheduling model** | Linux `systemd` timers / `cron` | Built-in long-running daemon | Smaller attack surface & blast radius; standard Linux observability via `journald`. |
| **Default delete posture** | Dry-run + append-only (`403`/`409`) + IAM `Deny` | Delete-enabled backup creds | Compromised production host must not destroy immutable backup history. |
| **Healthcheck auth** | TCP readiness (`nc -z`) in Compose | `wget` with bearer token in argv | Avoids exposing `PLAKAR_SERVER_TOKEN` in container process lists (`ps`). |
| **Air-gapped plugin supply** | Offline `pkg build` / Signify-verified `.ptar` | Online-only registry pull | Supports disconnected/regulated environments while preserving signature verification. |
| **Key custody** | Zero-trust user passphrase + split custody | Cloud KMS escrow / backdoor | Eliminates insider/vendor breach vector; documented operational risk (`R-6`). |

## 10. Prioritization (RICE), Success Metrics & Rubrics

### RICE Prioritization Matrix
Formula: `(Reach × Impact × Confidence) / Effort (person-months)` (`Reach`: `1–10` stores/quarter; `Impact`: `0.25–3.0`).

| Initiative | Reach | Impact | Confidence | Effort (PM) | RICE Score | Priority |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Automated DR & Tamper Drill (`dr-drill.sh`)** | 10 | 2.0 | 100% | 0.25 | **80.0** | P0 — Done |
| **Hardened `systemd` & Container Templates** | 9 | 2.0 | 100% | 0.5 | **36.0** | P0 — Done |
| **AWS S3 WORM + IAM Deny-Delete IaC** | 8 | 2.5 | 90% | 0.5 | **36.0** | P0 — Done |
| **Customer Validation Interviews (`3–5` admins)** | 10 | 2.5 | 90% | 0.5 | **45.0** | P1 — Next |
| **Offline Local LLM Quality-Bar Eval (Ollama)** | 6 | 1.5 | 80% | 0.5 | **14.4** | P1 — Next |
| **Multi-Source Snapshots (upstream `v1.2.0`)** | 8 | 2.5 | 80% | 2.0 | **8.0** | P2 — Later |

### Success Metrics & Benchmarks
- **North Star Metric:** *Verified Restorable Snapshots per Active Store* (30-day rolling).
- **Verified Engine Baseline (Korpus 1M, `v1.0.6` → `v1.1.3`):** Backup `~3m → ~2m (−33%)`, Sync `~5m → ~4m (−20%)`, Restore `~60m → ~3m (−95%)`, Peak RAM `−40% to −66%`, Cache footprint `−55%`.
- **Full `20/24` Release Readiness Gate, Integration Evaluation Rubric, P0–P3 Severity Matrix & Risk Register:** See the root [`README.md`](../../README.md#product-management-rubrics).

### Related Product & Validation Documents
- [`VAULTOPS-ONE-PAGER.md`](./VAULTOPS-ONE-PAGER.md) — Executive brief
- [`RUBRIK-RSCP-PRODUCT-ANALYSIS.md`](./RUBRIK-RSCP-PRODUCT-ANALYSIS.md) — Public-source RSC-P teardown & self-service diagnostics proposal
- [`CUSTOMER-VALIDATION-TEMPLATE.md`](./CUSTOMER-VALIDATION-TEMPLATE.md) — Interview kit & decision-log template
- [`vaultops/homelab-rto-rpo-report-template.md`](../../vaultops/homelab-rto-rpo-report-template.md) — Measured VM RTO/RPO template
- [`vaultops/local-llm-eval-template.md`](../../vaultops/local-llm-eval-template.md) — Offline Ollama + MCP quality-bar protocol

## 11. Open Risks & Follow-Ups

1. **R-6 (Passphrase Loss):** Establish dual-custody / physical-safe recovery procedures for air-gapped vaults (no backdoor exists).
2. **Evidence Generation:** Execute [`vaultops/dr-drill.sh`](../../vaultops/dr-drill.sh), `terraform validate`, `docker compose config`, and `systemd-analyze security` in target Linux/AWS environments to archive signed run reports before promoting metrics as production SLAs.
3. **Key Rotation & AWS KMS CMK:** Document periodic KMS key rotation audit logs and S3 Object Lock Compliance vs Governance sign-off with security owners before production rollout.
