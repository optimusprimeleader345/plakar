# VaultOps — Infrastructure, Backup/DR & Security Labs

This directory extends the open-source [Plakar](https://github.com/PlakarKorp/plakar) backup engine with **runnable operational artifacts, Linux hardening templates, containerized networking labs, and automated Disaster Recovery (DR) drills**.

> **Attribution & Scope Transparency:**
> The core backup engine, Kloset immutable store, cryptography implementation, CLI/TUI, Web UI, `server/httpd/`, and `plugins/docker.go` belong to upstream **PlakarKorp/plakar** (ISC License), with cryptography audited by Jean-Philippe Aumasson ([Feb 2025 Audit](../docs/audit/2025-02-cryptography.md)).
> Everything inside `vaultops/` (plus the Product Requirements Document, KPIs, Rubrics, and Skills Evidence Matrix in the root [README.md](../README.md)) is the **VaultOps** operational, DR-engineering, infrastructure-hardening, and product-management layer built on top of it.

## Contents

| Artifact | Skill Domain | What It Demonstrates |
| :--- | :--- | :--- |
| [../docs/product/VAULTOPS-ONE-PAGER.md](../docs/product/VAULTOPS-ONE-PAGER.md) | **Product Management (One-Pager)** | Executive 1-page product brief linking problem, architecture, KPIs, tradeoffs, and operational proof points. |
| [../docs/product/VAULTOPS-PRD.md](../docs/product/VAULTOPS-PRD.md) | **Product Management (PRD)** | Standalone PRD covering personas, JTBD, operating modes (incl. air-gapped), MoSCoW FRs/NFRs, RICE prioritization, user stories, decision log, and risks. |
| [../docs/product/RUBRIK-RSCP-PRODUCT-ANALYSIS.md](../docs/product/RUBRIK-RSCP-PRODUCT-ANALYSIS.md) | **Market / Product Analysis (RSC-P)** | One-page public-source teardown of Rubrik Security Cloud – Private (users, Air-Gap Diagnostic Paradox, zero-egress self-service diagnostics proposal). |
| [../docs/product/CUSTOMER-VALIDATION-TEMPLATE.md](../docs/product/CUSTOMER-VALIDATION-TEMPLATE.md) | **Customer Discovery Kit** | Mom-Test interview guide, outreach script, `PENDING` interview log, and PRD-change synthesis template for `3–5` real admins. |
| [homelab-rto-rpo-report-template.md](./homelab-rto-rpo-report-template.md) | **Home-Lab RTO/RPO Report** | VirtualBox/Proxmox + Linux VM backup/restore measurement guide and blank 1-page RTO/RPO sheet (fill only with real runs). |
| [local-llm-eval-template.md](./local-llm-eval-template.md) | **Air-Gapped Local LLM Eval** | Offline Ollama + read-only `plakar mcp` 10-prompt evaluation protocol & quality-bar rubric (grounding, hallucination, safety refusals, latency). |
| [docker-compose.yml](./docker-compose.yml) | **Virtualization, Containers & Networking** | Isolated multi-container lab on a private Docker bridge network (`vaultops-net`) with non-root execution, `cap_drop: [ALL]`, `no-new-privileges`, `read_only` rootfs, `tmpfs`, persistent volumes, and append-only TLS/Bearer-auth `plakar server`. |
| [systemd/](./systemd/) | **Linux Administration & Hardening** | Production-grade systemd service & persistent timer units for scheduled backups and independent `plakar check` verification, using `EnvironmentFile=` secrets (no CLI-arg leakage in `ps`), `ProtectSystem=strict`, `PrivateTmp=true`, and empty `CapabilityBoundingSet=`. |
| [aws/](./aws/) | **AWS Cloud, IaC & IAM Security** | Terraform S3 vault (SSE-KMS, Object Lock WORM, versioning, public-access block, TLS-only policy, lifecycle tiering) + least-privilege IAM policy with explicit `Deny` on `s3:Delete*` / `BypassGovernanceRetention`. |
| [airgap-runbook.md](./airgap-runbook.md) | **Air-Gapped Backup & Cold-Vault DR** | Zero-internet zone-transfer SOP using self-contained `.ptar` archives (`plakar ptar`), SHA-256 chain-of-custody manifests, offline `plakar check` / `pkg build`, split-custody passphrases, and clean-room recovery checklist. |
| [dr-drill.sh](./dr-drill.sh) | **Backup, Recovery & Tamper Detection** | End-to-end automated DR game-day script: builds a SHA-256 baseline manifest, creates an encrypted Kloset store (80-bit+ entropy passphrase), runs backup, verifies with `plakar check`, **simulates packfile corruption** on a copy and confirms detection, performs a clean-room restore + `sha256sum -c`, and emits an RTO/RPO summary JSON. |
| [networking-tls-lab.md](./networking-tls-lab.md) | **Networking, TLS & Firewalling** | Complete lab guide for TLS CA/cert generation (`openssl`), `plakar server` HTTP/TLS protocol (`Range` headers, append-only `409 Conflict` / `403 Forbidden`, constant-time Bearer auth), least-privilege `ufw`/`nftables` rules, Nginx reverse-proxy termination, and packet/socket troubleshooting (`ss`, `curl`, `openssl s_client`, `tcpdump`). |

## Quick Verification Guide

### 1. Run the Automated DR & Tamper-Detection Drill (Linux / macOS / WSL)

Requires `plakar` in `PATH` (or set `PLAKAR_BIN=/path/to/plakar`):

```sh
chmod +x vaultops/dr-drill.sh
./vaultops/dr-drill.sh
```

Expected stages:
1. Generates deterministic sample tree + `SHA256SUMS` baseline.
2. Creates an encrypted Kloset store (zero-trust, high-entropy passphrase via `PLAKAR_PASSPHRASE`).
3. Backs up the dataset and records **backup duration**.
4. Runs `plakar check` and asserts exit code `0`.
5. Clones the store and corrupts a packfile byte; asserts `plakar check` **fails** (detecting tampering/bit-rot).
6. Restores into a clean-room directory and verifies byte-for-byte integrity with `sha256sum -c`.
7. Outputs a structured JSON report with measured backup/check/restore durations and PASS/FAIL gates.

### 2. Run the Hardened Containerized Store Lab

```sh
# 1. Generate a local TLS cert + key into vaultops/certs/ (see networking-tls-lab.md)
# 2. Export a strong bearer token (never passed as a CLI flag)
export PLAKAR_SERVER_TOKEN="$(openssl rand -hex 32)"
export PLAKAR_PASSPHRASE="vaultops-$(openssl rand -hex 24)"

# 3. Start the hardened append-only server on the isolated bridge network
docker compose -f vaultops/docker-compose.yml up -d --build plakar-server

# 4. Run a client container command over HTTPS on vaultops-net
docker compose -f vaultops/docker-compose.yml --profile ops run --rm plakar-client ls
```

### 3. Deploy Linux `systemd` Backup & Verify Timers

```sh
sudo install -d -m 0700 /etc/vaultops
sudo install -m 0644 vaultops/systemd/plakar-*.service vaultops/systemd/plakar-*.timer /etc/systemd/system/
# Create /etc/vaultops/plakar.env (chmod 0600) with PLAKAR_PASSPHRASE and target paths
sudo systemctl daemon-reload
sudo systemctl enable --now plakar-backup.timer plakar-verify.timer
systemctl list-timers 'plakar-*'
```

## Resume & Interview Checklist

Before listing any VaultOps metric or lab on your resume, run it yourself and record:
- Your own measured `dr-drill.sh` output (backup/check/restore wall-clock times, snapshot size, tamper-detection result).
- `docker inspect` / `systemctl analyze security plakar-backup.service` hardening scores.
- `openssl s_client -connect localhost:9876` output confirming TLS handshake + `401 Unauthorized` without Bearer token + `403 Forbidden` on `DELETE` without `-allow-delete`.
