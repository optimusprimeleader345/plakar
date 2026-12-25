<div align="center">

<img src="./docs/banner.png" alt="Plakar: open source backup engine" />

# Plakar: Open Source Backup Engine

**Encrypted, deduplicated, verifiable, and scalable.**

Back up anything, store anywhere, restore everywhere — with zero-trust encryption, immutable snapshots, and no vendor lock-in.

[![Version](https://img.shields.io/badge/Version-v1.1.4%20(main%3A%20v1.2.0--devel)-blue?style=for-the-badge)](./CHANGELOG.md)
[![Go](https://img.shields.io/badge/Go-1.26.10-00ADD8?logo=go&logoColor=white&style=for-the-badge)](./go.mod)
[![License](https://img.shields.io/badge/License-ISC-green?style=for-the-badge)](./LICENSE)
[![Crypto Audit](https://img.shields.io/badge/Crypto%20Audit-Verified%20(2025)-success?style=for-the-badge)](./docs/audit/2025-02-cryptography.md)

[![Join our Discord community](https://img.shields.io/badge/Discord-Join%20Us-purple?logo=discord&logoColor=white&style=for-the-badge)](https://discord.gg/uuegtnF2Q5)
[![Subscribe on YouTube](https://img.shields.io/badge/YouTube-Subscribe-red?logo=youtube&logoColor=white&style=for-the-badge)](https://www.youtube.com/@PlakarKorp)
[![Join our Subreddit](https://img.shields.io/badge/Reddit-Join%20r%2Fplakar-orange?logo=reddit&logoColor=white&style=for-the-badge)](https://www.reddit.com/r/plakar/)

[Deutsch](https://www.readme-i18n.com/PlakarKorp/plakar?lang=de) |
[Español](https://www.readme-i18n.com/PlakarKorp/plakar?lang=es) |
[français](https://www.readme-i18n.com/PlakarKorp/plakar?lang=fr) |
[日本語](https://www.readme-i18n.com/PlakarKorp/plakar?lang=ja) |
[한국어](https://www.readme-i18n.com/PlakarKorp/plakar?lang=ko) |
[Português](https://www.readme-i18n.com/PlakarKorp/plakar?lang=pt) |
[Русский](https://www.readme-i18n.com/PlakarKorp/plakar?lang=ru) |
[中文](https://www.readme-i18n.com/PlakarKorp/plakar?lang=zh)

</div>

---

## Table of Contents

1. [Executive Overview](#executive-overview)
2. [VaultOps Infrastructure, DR & Security Evidence Matrix](#vaultops-infrastructure-dr--security-evidence-matrix)
3. [Product Requirements Document (PRD)](#product-requirements-document-prd)
   - [Problem Statement & Opportunity](#problem-statement--opportunity)
   - [Vision & Value Proposition](#vision--value-proposition)
   - [Target Personas & Jobs-to-be-Done](#target-personas--jobs-to-be-done)
   - [Goals & Non-Goals](#goals--non-goals)
   - [Functional Requirements (MoSCoW)](#functional-requirements-moscow)
   - [Non-Functional Requirements](#non-functional-requirements)
   - [User Stories & Acceptance Criteria](#user-stories--acceptance-criteria)
   - [Assumptions, Constraints & Dependencies](#assumptions-constraints--dependencies)
4. [System Architecture](#system-architecture)
   - [High-Level Architecture Diagram](#high-level-architecture-diagram)
   - [Backup, Verify & Restore Flow](#backup-verify--restore-flow)
   - [Repository Module Map](#repository-module-map)
5. [Security, Cryptography & Threat Model](#security-cryptography--threat-model)
6. [Metrics, Benchmarks & KPIs](#metrics-benchmarks--kpis)
   - [Verified Performance Benchmarks](#verified-performance-benchmarks)
   - [Product KPI Framework & North Star Metric](#product-kpi-framework--north-star-metric)
   - [Engineering & Reliability SLOs](#engineering--reliability-slos)
7. [Product Management Rubrics](#product-management-rubrics)
   - [Feature Prioritization Rubric (RICE)](#feature-prioritization-rubric-rice)
   - [Release Readiness & Quality Gate Rubric](#release-readiness--quality-gate-rubric)
   - [Integration Ecosystem Evaluation Rubric](#integration-ecosystem-evaluation-rubric)
   - [Data-Safety Incident Severity Matrix](#data-safety-incident-severity-matrix)
8. [Risk Register & Mitigation Matrix](#risk-register--mitigation-matrix)
9. [Product Roadmap](#product-roadmap)
10. [Quickstart & Installation](#quickstart--installation)
11. [CLI Reference Summary](#cli-reference-summary)
12. [Development, Web UI & MCP Server](#development-web-ui--mcp-server)
13. [Releasing, Contributing & Community](#releasing-contributing--community)

---

## Executive Overview

**Plakar** is an open-source, zero-trust backup engine powered by [**Kloset**](https://www.plakar.io/posts/2025-04-29/kloset-the-immutable-data-store) (an immutable, content-addressed data store) and [**`.ptar`**](https://www.plakar.io/posts/2025-06-27/it-doesnt-make-sense-to-wrap-modern-data-in-a-1979-format-introducing-.ptar/) (a modern, self-contained, encrypted, deduplicated archive format). Developed in the open since March 2021, Plakar unifies CLI workflows, a built-in web UI, an HTTP/gRPC store server, a plugin ecosystem, an AI assistant, and a Model Context Protocol (MCP) server in a single Go binary.

| Attribute | Details |
| :--- | :--- |
| **Product Category** | Open-Source Backup, Recovery & Data Protection Engine |
| **Latest Release / Main Branch** | `v1.1.4` (stable release notes in [CHANGELOG.md](./CHANGELOG.md)) · `v1.2.0-devel` (`main`) |
| **Core Storage Engine** | [PlakarKorp/kloset](https://github.com/PlakarKorp/kloset) (immutable, content-addressed store) |
| **Primary Interfaces** | CLI/TUI (`30` subcommands), Web UI (React + Tailwind), HTTP Store Server, MCP Server |
| **Tech Stack** | Go `1.26.10`, React/TypeScript/pnpm/Turborepo, gRPC plugins, Pebble/SQLite caches |
| **License** | [ISC](./LICENSE) (permissive open source) |
| **Security Posture** | Independently audited cryptography ([Feb 2025 audit](./docs/audit/2025-02-cryptography.md)) |

### What Sets Plakar Apart

- **Browsable & diffable snapshots** — inspect contents, diff two snapshots, mount via FUSE/HTTP, or restore a single file without unpacking everything.
- **Independent cryptographic verification** — `plakar check` verifies data and metadata integrity without restoring a single byte.
- **Deduplicated & compressed storage** — content-defined chunking (CDC) with Zstd/LZ4 keeps multi-snapshot storage costs low.
- **Zero-trust client-side encryption** — data and metadata are encrypted before leaving the client; storage backends never see plaintext.
- **Portable & extensible** — gRPC-based integrations for filesystems, S3-compatible object stores, databases, Kubernetes, SaaS, and `.ptar` archives.

---

## VaultOps Infrastructure, DR & Security Evidence Matrix

**VaultOps** packages this repository with standalone product docs ([**One-Pager**](./docs/product/VAULTOPS-ONE-PAGER.md) · [**PRD**](./docs/product/VAULTOPS-PRD.md)) and runnable **Linux, Docker, AWS S3 (WORM), networking/TLS, air-gapped cold-vault, backup/DR, and zero-trust security** artifacts inside [`vaultops/`](./vaultops/).

> **Attribution & Scope Note:** Core backup engine, Kloset immutable store, CLI/TUI, Web UI, `server/httpd/`, `plugins/docker.go`, and the February 2025 cryptography audit are upstream **PlakarKorp/plakar** (ISC License). The standalone **One-Pager / PRD** (`docs/product/`), **`vaultops/`** labs (`docker-compose.yml`, hardened `systemd` units, AWS Terraform + IAM policy, air-gapped runbook, automated tamper/DR drill, TLS/firewall guide), KPIs, and PM rubrics form the **VaultOps operational & product-management showcase** built on top of Plakar.

| Skill Domain | Concrete Evidence in This Repository | Hands-On VaultOps Artifact | Verification / Proof Command |
| :--- | :--- | :--- | :--- |
| **Product Management (PRD / One-Pager)** | Real benchmarks ([`CHANGELOG.md`](./CHANGELOG.md)), threat model, MoSCoW requirements, RICE scoring, `20/24` release gate | Executive brief ([`VAULTOPS-ONE-PAGER.md`](./docs/product/VAULTOPS-ONE-PAGER.md)), standalone PRD ([`VAULTOPS-PRD.md`](./docs/product/VAULTOPS-PRD.md)), [RSC-P analysis](./docs/product/RUBRIK-RSCP-PRODUCT-ANALYSIS.md), & [customer validation kit](./docs/product/CUSTOMER-VALIDATION-TEMPLATE.md) | Direct shareable docs links |
| **Linux Administration & Sandboxing** | Unix domain sockets & `flock` ([`cached/flock_unix.go`](./cached/flock_unix.go)), FUSE mounts & `-allow-others` ([`subcommands/mount/mount.go`](./subcommands/mount/mount.go)), env-only secrets (avoiding `ps` leakage), xattrs, `0700` socket dirs | Hardened `systemd` units ([`vaultops/systemd/`](./vaultops/systemd/)) + [VM home-lab RTO/RPO template](./vaultops/homelab-rto-rpo-report-template.md) | `systemd-analyze security plakar-backup.service` · `systemctl list-timers 'plakar-*'` |
| **Virtualization & Containers (Docker)** | Multi-stage static Go build on SHA-256-pinned Alpine `3.24` non-root image ([`Dockerfile`](./Dockerfile)); container plugin runner with `--cap-drop ALL`, `--security-opt no-new-privileges`, `--read-only --tmpfs /tmp`, SELinux `:Z` relabeling ([`plugins/docker.go`](./plugins/docker.go)); Kubernetes integration support | Isolated multi-container lab on private bridge subnet `172.28.0.0/24` with read-only rootfs, dropped capabilities, `tmpfs`, persistent volumes, and healthcheck ([`vaultops/docker-compose.yml`](./vaultops/docker-compose.yml)) | `docker compose -f vaultops/docker-compose.yml up -d --build plakar-server` |
| **AWS Cloud, IaC & IAM Security** | S3-compatible object store support & 3-2-1 `sync` ([`subcommands/sync/sync.go`](./subcommands/sync/sync.go)) | Terraform S3 vault (SSE-KMS rotation, **Object Lock WORM**, versioning, public-access block, TLS-only policy, lifecycle tiering) + least-privilege IAM policy denying `s3:Delete*` & `BypassGovernanceRetention` ([`vaultops/aws/`](./vaultops/aws/)) | `terraform validate` · `aws s3api get-object-lock-configuration` |
| **Air-Gapped Backup & Local AI** | Offline Kloset stores, self-contained encrypted `.ptar` archives ([`subcommands/ptar/ptar.go`](./subcommands/ptar/ptar.go)), offline `pkg build` & Signify verification, read-first `plakar mcp` | Two-zone air-gapped transfer SOP ([`vaultops/airgap-runbook.md`](./vaultops/airgap-runbook.md)) + offline Ollama + MCP quality-bar eval ([`vaultops/local-llm-eval-template.md`](./vaultops/local-llm-eval-template.md)) | `sha256sum -c SHA256SUMS` · offline `plakar check` |
| **Networking & Transport Security** | HTTP/TLS resource server ([`server/httpd/httpd.go`](./server/httpd/httpd.go), [`subcommands/server/server.go`](./subcommands/server/server.go)): `Range` byte-slice streaming, `ReadHeaderTimeout: 10s`, `MaxHeaderBytes: 64 KiB`, mid-stream write-deadline abort, loopback warning, gRPC over Unix sockets, CORS/same-origin Web UI API | Local CA & SAN cert generation (`openssl`), least-privilege `ufw`/`nftables` rules, Nginx TLS-terminating reverse proxy with rate limiting, and `ss`/`curl`/`tcpdump` runbook ([`vaultops/networking-tls-lab.md`](./vaultops/networking-tls-lab.md)) | `openssl s_client -connect 127.0.0.1:9876 -CAfile vaultops/certs/ca.crt` · `ss -tulpn` |
| **Backup & Disaster Recovery (DR)** | Kloset immutable content-addressed store, CDC dedup, 3-2-1 `sync`, `.ptar` archives, dry-run `prune` + 7-day `maintenance` delay, `repair` exclusive locking, verified 1M-item Korpus RTO/RAM benchmarks ([`CHANGELOG.md`](./CHANGELOG.md)) | Automated end-to-end DR & tamper-detection drill generating SHA-256 manifests, creating encrypted store, verifying `check`, **flipping packfile bytes** to prove corruption detection, and clean-room restore ([`vaultops/dr-drill.sh`](./vaultops/dr-drill.sh)) | `./vaultops/dr-drill.sh` *(outputs JSON RTO/check/restore report)* |
| **Security & Zero-Trust Engineering** | Audited crypto (Argon2id `256 MiB`, AES-256-KW, AES-256-GCM-SIV, keyed BLAKE3 — [audit](./docs/audit/2025-02-cryptography.md)), 80-bit passphrase entropy gate ([`subcommands/create/create.go`](./subcommands/create/create.go)), constant-time Bearer auth (`subtle.ConstantTimeCompare`), append-only HTTP (`409`/`403`), Signify package signing ([`signify/`](./signify/)), strict restore confinement, opt-in MCP write gates ([`threat_model.md`](./.oss-scanner/threat_model.md)) | Fail-closed lab defaults (`no-new-privileges`, `cap_drop: [ALL]`, no `-allow-delete`, `0600` key/env permissions, `.gitignore` blocking `certs/` & `*.key`), plus negative security test probes (`401` unauth, `403` delete) | `curl -i -X DELETE ...` → `403 Forbidden` · `plakar pkg add` verifies Signify signature |

### VaultOps Operational Topology (Containerized Lab)

```mermaid
flowchart LR
    subgraph Host["Linux Host (ufw / nftables)"]
        Timers["systemd Timers (backup + verify, ProtectSystem=strict, CapDrop)"]
        subgraph Net["Docker Bridge: vaultops-net (172.28.0.0/24)"]
            Client["plakar-client Container (non-root, read-only rootfs, cap_drop ALL)"]
            Server["plakar-server Container (HTTPS :9876, Bearer Auth, Append-Only)"]
        end
        Store["Named Volume: plakar-store (Encrypted Kloset Packfiles)"]
        Cache["Named Volume: plakar-cache"]
        Certs["Read-Only Mount: /certs (TLS Cert + Key, 0600)"]
    end

    Client -->|"TLS + Bearer Token + Range GET/PUT"| Server
    Server --> Store
    Server --> Cache
    Certs -.-> Server
    Timers -->|"EnvironmentFile (0600)"| Store
```

*Start with [`vaultops/README.md`](./vaultops/README.md) for step-by-step execution and verification instructions.*

---

## Product Requirements Document (PRD)

### Problem Statement & Opportunity

Modern teams and individuals store critical data across heterogeneous environments (local disks, cloud object stores, databases, Kubernetes clusters, and SaaS platforms). Existing backup solutions force painful trade-offs:

1. **Legacy formats (`tar`, `rsync`)** lack built-in encryption, deduplication, immutability, and fast single-file recovery.
2. **Untrusted storage risk** — teams want cheap public cloud storage (S3, third-party hosts) without trusting the provider with plaintext data or metadata.
3. **Unverified backups ("Schrödinger's backup")** — organizations routinely discover corruption only during an outage because verification requires expensive full restores.
4. **Vendor lock-in & high operational overhead** — proprietary backup appliances hide data behind closed formats and require complex always-on agents/daemons.
5. **Slow restores & excessive resource use** — restoring millions of small files often takes hours and gigabytes of RAM, violating Recovery Time Objectives (RTO).

**Opportunity:** Deliver a single, fast, open-source, auditable backup engine with zero-trust encryption, instant browsability, pluggable integrations, and dramatically lower restore latency and memory overhead.

### Vision & Value Proposition

> **Vision:** Make verifiable, zero-trust backups as simple, portable, and reliable as version control — for every developer, SRE, and organization.

> **Core Product Principle** (from [AGENTS.md](./AGENTS.md)): *"Data loss is the failure that matters: prefer refusing to act over acting on a guess."*

### Target Personas & Jobs-to-be-Done

| Persona | Profile | Primary Jobs-to-be-Done (JTBD) | Key Pain Points | Success Metric |
| :--- | :--- | :--- | :--- | :--- |
| **Developer / Homelab User** | Manages personal laptops, NAS, or VPS instances | *When I protect personal/project data, I want simple CLI or Web UI backups to local disk or S3 so I can restore any file version fast.* | Complex daemon setups, opaque formats, high cloud storage bills | Time to first verified backup (`< 5 min`) |
| **SRE / Platform Engineer** | Operates production servers, DBs, and Kubernetes | *When managing multi-env fleets, I want scriptable, deduplicated, 3-2-1 synced backups with predictable RTO/RAM ceilings.* | Slow restores, OOM crashes on large trees, failed silent backups | Restore time, Peak RAM, Backup success rate |
| **Security & Compliance Lead** | Audits data protection & encryption posture | *When evaluating backup vendors, I need independently audited crypto, zero-trust storage, signed plugins, and tamper-evident checks.* | Unaudited custom crypto, unverified third-party plugins, plaintext metadata | 100% encrypted data/metadata, signed plugin adoption |
| **AI-Assisted Operator** | Uses coding/ops agents and internal tooling | *When investigating incidents, I want safe, read-only-by-default MCP tools so an AI agent can inspect, diff, and check backups without risking deletion.* | Unsafe agent permissions, hallucinated destructive commands | 0 unintended destructive MCP actions |

### Goals & Non-Goals

#### Goals
- Guarantee **zero-trust confidentiality and integrity** assuming all remote storage is attacker-controlled.
- Support **sub-5-minute backup and restore** on 1M-item workloads with bounded memory (`< 2 GiB` peak RAM).
- Enable **3-2-1 backup strategies** via first-class `sync`, `archive`, and `.ptar` export workflows.
- Provide **safe, scriptable interfaces** across CLI, TUI, Web UI, HTTP server, and MCP with explicit opt-in for destructive actions.
- Maintain **open, permissive extensibility** through signed `.ptar` integration packages running out-of-process over gRPC.

#### Explicit Non-Goals
- **No built-in scheduler daemon:** Plakar deliberately leaves scheduling to OS-native tools (`cron`, `systemd` timers) to minimize blast radius and failure modes.
- **No storage engine internals in this repo:** Core snapshot, packfile, and B-tree VFS mechanics live in [`PlakarKorp/kloset`](https://github.com/PlakarKorp/kloset).
- **No proprietary cloud lock-in:** Cloud services (`plakar.io`) are optional enhancements for prebuilt packages/reporting; core workflows run fully offline and open source.
- **No implicit destructive defaults:** `prune` and `remove_snapshots` default to dry-run reporting unless `-apply` / `apply: true` is explicitly supplied.

### Functional Requirements (MoSCoW)

| ID | Requirement | Module / Interface | Priority | Status |
| :--- | :--- | :--- | :--- | :--- |
| **FR-1** | Create, configure, and manage encrypted Kloset repositories | `create`, `config`, `info` | **Must Have** | Shipped |
| **FR-2** | Create deduplicated, compressed, encrypted snapshots (incl. multi-dir) | `backup`, `cached` | **Must Have** | Shipped |
| **FR-3** | Restore full snapshots or targeted subpaths safely without path escape | `restore` | **Must Have** | Shipped |
| **FR-4** | Cryptographically verify snapshots without restoring data | `check`, `digest`, `diag` | **Must Have** | Shipped |
| **FR-5** | Browse, search, diff, mount (FUSE/HTTP), and read snapshot files | `ls`, `cat`, `diff`, `locate`, `mount` | **Must Have** | Shipped |
| **FR-6** | Apply retention policies (dry-run default), garbage collect, and repair | `prune`, `maintenance`, `rm`, `repair` | **Must Have** | Shipped |
| **FR-7** | Synchronize stores across locations (3-2-1) and export `.ptar` archives | `sync`, `archive`, `ptar`, `dup` | **Must Have** | Shipped |
| **FR-8** | Manage signed, out-of-process gRPC integrations (sources & stores) | `pkg`, `plugins/`, `signify/` | **Should Have** | Shipped |
| **FR-9** | Serve repositories over HTTP/TLS and provide an interactive Web UI | `server`, `ui`, `api/`, `ui/web/` | **Should Have** | Shipped |
| **FR-10** | Expose read-first MCP tools & AI assistant for backup operations | `mcp`, `assistant/` | **Could Have** | Shipped (Beta) |
| **FR-11** | Multi-source snapshots spanning independent data origins | `backup` + `kloset` | **Should Have** | In Progress |
| **FR-12** | Direct importer-to-exporter transfer bypassing Kloset staging | `plugins/` + SDK | **Could Have** | Planned |

### Non-Functional Requirements

| Category | Requirement | Target / Standard | Verification Method |
| :--- | :--- | :--- | :--- |
| **Security** | Zero-trust client-side AEAD encryption & keyed MACs | Argon2id + AES-256-KW + AES-256-GCM-SIV + Keyed BLAKE3 | External crypto audit + automated tests |
| **Reliability** | No unhandled panics on malformed or hostile input | Zero `panic` calls outside `main` and `init` | Code review, `go vet`, fuzz/error-path tests |
| **Data Safety** | Safe restore confinement (no symlink/traversal escape) | Strictly confine writes under `-to DIR` | Integration tests + threat-model review |
| **Performance** | High-throughput backup/restore at 1M-item scale | `<= 3 min` backup, `<= 3 min` restore (Korpus 1M) | Korpus benchmark suite |
| **Resource Efficiency** | Bounded RAM via disk spilling & cache redesign | `< 1.5 GiB` backup, `< 1.0 GiB` restore peak RAM | Benchmark profiling |
| **Portability** | Cross-platform binary & archive support | Linux, macOS, Windows (AMD64/ARM64) | `.github/workflows/go*.yml`, GoReleaser |
| **Maintainability** | Clear concurrency ownership & error wrapping | Every goroutine owned; errors wrapped with `%w` | CI tests + linting rules |

### User Stories & Acceptance Criteria

| Story ID | User Story | Key Acceptance Criteria |
| :--- | :--- | :--- |
| **US-1** | As a **developer**, I want to back up a directory to local or S3 storage in under 5 minutes. | `plakar at <store> create` and `backup <path>` succeed with passphrase; snapshot appears in `plakar ls`; data is encrypted at rest. |
| **US-2** | As an **SRE**, I want to verify backup integrity on a schedule without downloading/restoring full files. | `plakar check` validates MACs/structure and exits non-zero on corruption; works without writing restored files. |
| **US-3** | As an **SRE**, I want safe retention pruning that never deletes snapshots accidentally. | `plakar prune` prints candidates only until `-apply` is passed; `maintenance` honors the 7-day deletion delay. |
| **US-4** | As a **user**, I want to restore a single file from a historical snapshot quickly. | `plakar restore -to <dir> <id>:/path/to/file` restores only that path inside `<dir>`, refusing any escape via symlinks or `..`. |
| **US-5** | As a **security lead**, I want third-party integrations verified before execution. | `plakar pkg add` verifies Signify signatures against `signify/` trusted keys unless `-allow-unsigned` is explicitly passed. |
| **US-6** | As an **AI operator**, I want to query snapshots via MCP without giving write/delete rights by default. | `plakar mcp` exposes only read tools unless `--allow-backup`, `--allow-restore`, `--allow-sync`, or `--allow-delete` are explicitly enabled. |

### Assumptions, Constraints & Dependencies

- **Assumptions:** Users securely retain their repository passphrase (no backdoor recovery exists by design). External schedulers (`cron`/`systemd`) handle recurring triggers.
- **Constraints:** Release tags carry the compiled `ui/web/build` static assets; `main` intentionally excludes them and serves a placeholder page if built without `make ui`.
- **Key Dependencies:** [`kloset`](https://github.com/PlakarKorp/kloset) (storage engine), [`integration-sdk`](https://github.com/PlakarKorp/integration-sdk) (plugin contract), [`go-signify`](https://github.com/PlakarKorp/go-signify) (signature verification), [`modelcontextprotocol/go-sdk`](https://github.com/modelcontextprotocol/go-sdk) (MCP protocol), [`pebble/v2`](https://github.com/cockroachdb/pebble) & [`sqlite`](https://modernc.org/sqlite) (local caching).

---

## System Architecture

### High-Level Architecture Diagram

```mermaid
flowchart TB
    subgraph Clients["Client & Operator Surfaces"]
        CLI["CLI & TUI Renderer (30 subcommands, Bubbletea)"]
        WebUI["Web UI SPA (React, Tailwind, Storybook)"]
        MCPClient["AI Agents / MCP Clients (Read-first Tooling)"]
        HTTPClient["Remote Plakar Clients (HTTP/TLS Store API)"]
    end

    subgraph ControlPlane["Plakar Control Plane (This Repository)"]
        Cmd["subcommands/ & main.go (Cobra, Lifecycle, Exit Codes)"]
        API["api/ (JSON API, Auth, Signed URLs, Same-Origin)"]
        Server["server/httpd/ (Resource GET/PUT/DELETE, Bearer Auth, TLS)"]
        MCP["subcommands/mcp/ (Explicit Write-Tool Gates)"]
        Assistant["assistant/ (Anthropic & OpenAI Backends)"]
        Cache["cached/ (Local Cache Daemon, Unix Socket, flock)"]
        Ops["login/ · services/ · reporting/ · config/ · cookies/"]
    end

    subgraph CoreEngine["Kloset Engine & Security Layer"]
        Kloset["Kloset Immutable Store (github.com/PlakarKorp/kloset)"]
        CDC["CDC Chunker & Deduplication (go-cdc-chunkers)"]
        Comp["Compression (Zstd, LZ4, Snappy)"]
        Crypto["Zero-Trust Crypto (Argon2id, AES-256-KW, AES-256-GCM-SIV, BLAKE3)"]
        Signify["signify/ (Package Signature Verification)"]
    end

    subgraph Plugins["Extensibility Layer (Out-of-Process)"]
        PM["plugins/ & pkg (gRPC Runner & Docker Runtime)"]
        Importers["Importers (FS, S3, DBs, K8s, HTTP, Tar)"]
        Exporters["Exporters (FS, .ptar, Tar, Custom)"]
        Stores["Storage Connectors (Local FS, S3, HTTP Server, .ptar)"]
    end

    subgraph Targets["Storage & Source Targets"]
        Sources["Live Sources (Files, Databases, Cloud, K8s)"]
        Backends["Untrusted Storage Backends (Local Disk, Object Stores, Remote Host)"]
    end

    CLI --> Cmd
    WebUI --> API
    MCPClient --> MCP
    HTTPClient --> Server

    Cmd --> Kloset
    Cmd --> Cache
    Cmd --> Ops
    API --> Kloset
    API --> Assistant
    Server --> Kloset
    MCP --> Kloset

    Kloset --> CDC
    CDC --> Comp
    Comp --> Crypto

    Cmd --> PM
    Signify -.->|"Verifies .ptar pkgs"| PM
    PM --> Importers
    PM --> Exporters
    PM --> Stores

    Sources --> Importers
    Stores --> Backends
```

### Backup, Verify & Restore Flow

```mermaid
sequenceDiagram
    actor User
    participant CLI as Plakar CLI / UI
    participant Cache as cached Daemon
    participant Imp as Importer (FS/gRPC)
    participant Kloset as Kloset Pipeline (CDC + Zstd + Crypto)
    participant Store as Storage Backend (Untrusted)

    Note over User,Store: Backup Workflow
    User->>CLI: plakar at @repo backup /path
    CLI->>Cache: Acquire lock & warm cache
    CLI->>Imp: Walk source (dirpack prefetch)
    Imp-->>Kloset: Stream files & metadata
    Kloset->>Kloset: CDC chunk -> Compute keyed BLAKE3 MAC
    Kloset->>Cache: Deduplication lookup (MAC exists?)
    Kloset->>Kloset: Compress (Zstd/LZ4) -> Encrypt (AES-256-GCM-SIV)
    Kloset->>Store: Write immutable packfiles, states & snapshot header
    Store-->>CLI: Commit acknowledged
    CLI-->>User: Snapshot ID & summary stats

    Note over User,Store: Independent Verification Workflow
    User->>CLI: plakar at @repo check
    CLI->>Store: Fetch headers, indexes & chunks
    Store-->>Kloset: Ciphertext bytes (treated as untrusted)
    Kloset->>Kloset: Decrypt & verify MACs without writing files
    Kloset-->>User: Integrity PASS / FAIL

    Note over User,Store: Safe Restore Workflow
    User->>CLI: plakar at @repo restore -to /safe/dir <id>:/subpath
    CLI->>Store: Fetch required packfiles (parallel prefetch)
    Kloset->>Kloset: Decrypt, verify MAC & decompress
    CLI->>User: Confined write inside /safe/dir (no traversal/symlink escape)
```

### Repository Module Map

| Package / Directory | Responsibility |
| :--- | :--- |
| `main.go`, `cmd.go`, `complete.go` | Binary entrypoint, command dispatch, shell auto-completion |
| `subcommands/` | All `30` CLI commands (`backup`, `restore`, `check`, `sync`, `prune`, `mount`, `mcp`, etc.) |
| `api/` | REST/JSON API powering the Web UI (auth, signed URLs, same-origin checks, proxy, snapshots) |
| `ui/web/` | Embedded Web UI static mount (`ui.go`) and monorepo sources (`ui/web/src/`: React, Tailwind, Storybook) |
| `server/httpd/` | HTTP/TLS resource store server (`GET/PUT/DELETE /resources/{resource}/{mac}`, bearer auth) |
| `cached/` | Lightweight local cache maintenance & locking daemon (replaces legacy `agent` since `v1.1.3`) |
| `plugins/` | Out-of-process gRPC plugin host & Docker container execution layer |
| `signify/` | Cryptographic trust store, scope handling, and package signature verification |
| `assistant/` | Integrated AI assistant backend adapters (Anthropic & OpenAI SDKs) |
| `login/`, `cookies/`, `services/` | Authentication flows, session cookies, and optional `plakar.io` service clients |
| `reporting/` | Structured backup run reporting (HTTP & null sinks) |
| `appcontext/`, `config/`, `exitcodes/`, `task/`, `utils/` | Runtime context, INI/YAML configuration, typed exit codes, task tracking, helpers |
| `testing/`, `unittests/` | Shared test harnesses and unit test suites |

---

## Security, Cryptography & Threat Model

Plakar assumes **every byte stored in a remote repository is attacker-controlled**. Confidentiality and integrity derive strictly from the user's passphrase — never from storage backend trust.

The cryptographic design was independently reviewed by **Jean-Philippe Aumasson** ([February 2025 Audit](./docs/audit/2025-02-cryptography.md)), with all remediation recommendations implemented and verified:

| Layer | Primitive / Mechanism | Parameters / Implementation Notes |
| :--- | :--- | :--- |
| **Password KDF** | **Argon2id** (RFC 9106) | `Time: 4`, `Memory: 256 MiB` (`256 * 1024` KiB), `Threads: 1`, `KeyLen: 32` |
| **Subkey Wrapping** | **AES-256-KW** | Separates passphrase-derived key from data encryption subkey; includes integrity check |
| **Data & Metadata Encryption** | **AES-256-GCM-SIV** | Nonce-misuse-resistant AEAD covering both file contents and metadata |
| **Integrity & Dedup MACs** | **Keyed BLAKE3** | Replaced legacy checksums/HMAC-SHA256; prevents content-confirmation leakage |
| **Package Signing** | **Signify** (`go-signify`) | Verifies `.ptar` integration packages before installation unless `-allow-unsigned` |
| **Restore Safety** | **Strict Path Confinement** | Refuses symlink/traversal writes outside `-to DIR` |
| **Server & UI Auth** | **Bearer Token + Signed URLs + TLS** | `plakar ui` enforces generated token & same-origin checks; `plakar server` gates deletes via `-allow-delete` |
| **MCP Guardrails** | **Explicit Opt-In Write Gates** | Write/delete tools are unregistered unless explicitly flagged at server start |

For full threat-boundary details, see [`.oss-scanner/threat_model.md`](./.oss-scanner/threat_model.md) and [`SECURITY.md`](./SECURITY.md) (report vulnerabilities to `security@plakar.io`).

---

## Metrics, Benchmarks & KPIs

### Verified Performance Benchmarks

Measured using **Korpus (1,000,000 items)** on a 14-core Mac Mini (64 GiB RAM, NVMe storage), as published in [CHANGELOG.md](./CHANGELOG.md):

#### Operation Duration (`v1.0.6` vs `v1.1.3`)

| Operation | `v1.0.6` | `v1.1.3` | Change | Primary Driver |
| :--- | :---: | :---: | :---: | :--- |
| **Backup** | ~3 min | ~2 min | **−33%** | Reworked cache + streaming pipeline (+ `v1.1.4` dirpack prefetcher) |
| **Sync** | ~5 min | ~4 min | **−20%** | Smarter transfer & lock coordination |
| **Restore** | ~60 min | ~3 min | **−95%** | New restore algorithm, parallelism, prefetching & fewer syscalls |
| **Check** | ~1 min | ~1 min | — | Already bounded by fast MAC verification |

#### Peak RAM & Disk Footprint (`v1.0.6` vs `v1.1.3`)

| Metric | `v1.0.6` | `v1.1.3` | Change |
| :--- | :---: | :---: | :---: |
| **Backup Peak RAM** | ~3.0 GiB | ~1.3 GiB | **−43%** |
| **Sync Peak RAM** | ~3.6 GiB | ~1.7 GiB | **−52%** |
| **Restore Peak RAM** | ~2.3 GiB | ~0.8 GiB | **−66%** |
| **Check Peak RAM** | ~1.3 GiB | ~0.8 GiB | **−40%** |
| **Default On-Disk Cache (1M items)** | ~4.0 GiB | ~1.8 GiB | **−55%** |

```mermaid
xychart-beta
    title "Peak RAM on 1M-Item Korpus Benchmark (GiB — Lower Is Better; Left: v1.0.6, Right: v1.1.3)"
    x-axis ["Backup", "Sync", "Restore", "Check"]
    y-axis "Peak RAM (GiB)" 0 --> 4
    bar [3.0, 3.6, 2.3, 1.3]
    bar [1.3, 1.7, 0.8, 0.8]
```

#### Engineering Velocity (`v1.0.6` → `v1.1.3`, ~6 Months)

| Repository | Commits | Pull Requests |
| :--- | :---: | :---: |
| `plakar` | 421 | 250 |
| `kloset` | 599 | 274 |
| `integrations` | 1,090 | 206 |
| **Total Ecosystem** | **2,110** | **730** |

### Product KPI Framework & North Star Metric

> **North Star Metric (NSM):** **Verified Restorable Snapshots per Active Store**
> *(Count of snapshots backed up AND passing cryptographic `plakar check` without error within the last 30 days — measures real data-protection value, not vanity backup volume.)*

| Pillar | KPI | Definition / Formula | Target Benchmark | Measurement Source | Cadence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Acquisition** | Developer Installs | Weekly Homebrew, apt, Go, & binary downloads | Steady MoM growth | GitHub Releases / pkg stats | Weekly |
| **Activation** | Time-to-First-Verified-Backup | Median time from install to first passing `backup` + `check` | `< 5 min` | Quickstart UX testing / telemetry (opt-in) | Monthly |
| **Engagement** | Multi-Command Retention | % of active users running `>= 2` workflows (`backup` + `check`/`sync`/`ui`) | `>= 60%` | Community survey / CLI analytics | Quarterly |
| **Ecosystem** | Integration Adoption | % of stores using `>= 1` non-local integration (`s3`, DB, K8s) | `>= 45%` | Registry download counts | Monthly |
| **Reliability** | Verified Integrity Pass Rate | `checks_passed / total_checks_executed` | `>= 99.95%` | CI + field reporting | Continuous |
| **Performance** | Korpus Restore Latency | Wall-clock time to restore 1M items | `<= 3 min` | Automated benchmark suite | Per Release |
| **Security** | Signed Package Ratio | % of installed plugins passing Signify verification | `>= 99%` | `pkg` registry telemetry | Monthly |
| **Community** | Contributor & PR Velocity | External PR merge rate & median time-to-first-review | `< 72 hr` review | GitHub Insights | Monthly |

### Engineering & Reliability SLOs

| SLI | SLO Target | Error Budget / Escalation Policy |
| :--- | :---: | :--- |
| **Data Loss / Silent Corruption Defects** | **0** open Sev-0/P0 bugs | Immediate release freeze until root cause fixed & regression test added |
| **Unhandled Runtime Panics** | **0** outside `main` / `init` | Enforced in PR review & fuzzing; treated as P1 bug |
| **Cross-Platform CI Build & Test Pass Rate** | `>= 99%` on `main` | Red build blocks merges & release tags |
| **Restore Path-Escape Vulnerabilities** | **0** | Coordinated disclosure via `security@plakar.io`; immediate patch release |
| **Peak RAM Regression Tolerance (Korpus 1M)** | `<= +10%` per minor release | Must justify or optimize before release sign-off |

---

## Product Management Rubrics

### Feature Prioritization Rubric (RICE)

Formula:

$$\text{RICE Score} = \frac{\text{Reach} \times \text{Impact} \times \text{Confidence}}{\text{Effort (person-months)}}$$

- **Reach:** Users/stores affected per quarter (`1–10` normalized scale, where `10` = all stores).
- **Impact:** `3` = Massive, `2` = High, `1` = Medium, `0.5` = Low, `0.25` = Minimal.
- **Confidence:** `100%` (validated), `80%` (strong evidence), `50%` (hypothesis).
- **Effort:** Estimated person-months across `plakar` + `kloset` + docs/tests.

| Candidate Initiative | Reach (1–10) | Impact | Confidence | Effort (PM) | RICE Score | Priority |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Dirpack Prefetcher (shipped v1.1.4)** | 9 | 2.0 | 100% | 0.5 | **36.0** | P0 — Done |
| **Multi-Source Snapshots** | 8 | 2.5 | 80% | 2.0 | **8.0** | P1 — Next |
| **Scheduled Backup Config Templates** | 9 | 1.5 | 90% | 1.5 | **8.1** | P1 — Next |
| **Direct Importer → Exporter Transfer** | 5 | 2.0 | 80% | 1.5 | **5.3** | P2 — Later |
| **Enhanced MCP Diagnostics & Read Tools** | 4 | 1.5 | 80% | 1.0 | **4.8** | P2 — Later |
| **Expanded Web UI Storybook & Audit Views** | 6 | 1.0 | 80% | 1.5 | **3.2** | P2 — Later |

### Release Readiness & Quality Gate Rubric

Every release (`vX.Y.Z`) is scored across 6 dimensions (`1` = Critical Gap, `2` = Needs Work, `3` = Production Ready, `4` = Best-in-Class).

> **Go / No-Go Threshold:** **Minimum total score of `20 / 24`**, with **no dimension below `3`** and **Data Safety = `4`**.

| Dimension | 1 — Block Release | 2 — At Risk | 3 — Meets Bar | 4 — Exceeds Bar |
| :--- | :--- | :--- | :--- | :--- |
| **Data Safety & Integrity** | Known corruption or restore-loss path | Edge-case lock or partial-write risk | Dry-run defaults, safe locks, full `check` pass | Zero data-loss bugs + verified recovery & chaos tests |
| **Cryptography & Security** | Unaudited crypto change or auth bypass | Missing signature/origin validation | All threat-model gates pass; signed packages enforced | Independent audit aligned + regression security suite |
| **Performance & Memory** | `> 25%` regression or OOM on 1M items | `10–25%` regression | Within `±10%` of Korpus `v1.1.3` baseline | Measurable speedup or RAM/disk reduction |
| **Test Coverage & CI** | Failing CI or missing tests on new path | Flaky tests or manual verification only | Cross-platform CI green; unit/integration tests added | High/100% coverage on critical packages + benchmarks |
| **UX, CLI & Documentation** | Breaking flag changes undocumented | Missing migration note or UI mismatch | Updated CLI help, `CHANGELOG.md`, versioned docs | Polished TUI/Web UI + reproducible quickstarts |
| **Release Hygiene** | Tag built without `make release-ui` | Unverified UI bundle or missing tag notes | `release/vX.Y` branch clean; `make release-ui` verified | Automated GoReleaser, apt/Homebrew & checksums green |

### Integration Ecosystem Evaluation Rubric

Used to approve and rank new connectors (`importers`, `exporters`, `storage` plugins) in the Plakar ecosystem:

| Criterion | Weight | 1 (Weak) | 3 (Acceptable) | 5 (Strong) |
| :--- | :---: | :--- | :--- | :--- |
| **Security & Signing** | 25% | Unsigned, plaintext creds | Supports env/config secrets, signed | Signify-signed, least-privilege IAM, zero-trust safe |
| **Backup/Restore Fidelity** | 25% | Loses metadata/consistency | Consistent point-in-time snapshot | Atomic consistent snapshots + selective subpath restore |
| **Streaming & Dedup Efficiency** | 20% | Requires full local temp copy | Streams data with moderate RAM | Native streaming, parallel prefetch, high CDC dedup ratio |
| **Cross-Platform & Latency Resilience** | 15% | Linux-only, breaks on timeouts | Works Linux/macOS with retries | Linux/macOS/Windows, backoff, high-latency tolerant |
| **Maintenance & Community Demand** | 15% | Niche, no active maintainer | Clear demand, SDK-compliant | High demand, automated CI tests, monorepo integration |

*Scoring decision:* Weighted score **`>= 4.0`** → Official Tier-1 · **`3.0–3.9`** → Community Supported · **`< 3.0`** → Needs Design Revision.

### Data-Safety Incident Severity Matrix

| Severity | Definition | Example | Response SLA | Action |
| :--- | :--- | :--- | :--- | :--- |
| **P0 — Critical** | Data loss, silent corruption, auth/crypto break, restore path escape | Restore writes outside `-to DIR`; undetected MAC mismatch | Immediate (`< 2 hr`) | Freeze releases, publish advisory, issue hotfix |
| **P1 — High** | Backup/restore blocked with no workaround, runtime panic on common input | Unrecoverable stale lock; S3 backup panic | `< 24 hr` | Priority patch in next `release/vX.Y` bump |
| **P2 — Medium** | Degraded performance, wrong dry-run/filter behavior, non-fatal UI bug | `prune -group-by` scope bug; high RAM spike | Next minor/patch cycle | Track in milestone, add regression test |
| **P3 — Low** | Cosmetic UI/TUI issue, doc typo, minor ergonomics improvement | Help text wording, Storybook styling | Backlog | Community PR welcome |

---

## Risk Register & Mitigation Matrix

Grounded in [`.oss-scanner/threat_model.md`](./.oss-scanner/threat_model.md) and operational experience:

| Risk ID | Risk Description | Likelihood | Impact | Score | Mitigation Control | Owner |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| **R-1** | Malicious/corrupted bytes returned by untrusted storage backend | Medium | Critical | **High** | Authenticated encryption (AES-256-GCM-SIV), keyed BLAKE3 MACs, zero-panic parsing | Kloset / Core |
| **R-2** | Path traversal or symlink escape during `restore -to DIR` | Low | Critical | **High** | Strict confinement checks, refusing escapes outside target dir, adversarial tests | Core CLI |
| **R-3** | Compromised third-party integration package | Low | Critical | **High** | Signify signature verification by default (`signify/`); isolated gRPC/Docker process | Plugins / Security |
| **R-4** | Unauthenticated `plakar server` exposed to public network | Medium | High | **High** | Optional `-token` Bearer auth, TLS (`-cert`/`-key`), deletes disabled unless `-allow-delete` | Ops / Docs |
| **R-5** | Hostile filenames/content rendered inside Web UI (XSS) | Medium | High | **High** | Generated bearer token, signed URLs, same-origin enforcement, safe React rendering | Web UI / API |
| **R-6** | User loses repository passphrase (irrecoverable data) | Medium | Critical | **High** | Explicit UX warnings at `create`, no backdoor key escrow, documentation best practices | Product / Docs |
| **R-7** | Accidental destructive action by human or AI agent (MCP) | Medium | High | **Medium** | Dry-run defaults for `prune`/`rm`; MCP write tools unregistered unless explicitly enabled | CLI / MCP |
| **R-8** | Stale locks or memory leaks on long high-latency runs | Low | Medium | **Medium** | `cached` daemon replaces legacy agent; exclusive lock on `repair`; disk spilling default | Core / Cached |

---

## Product Roadmap

| Horizon | Milestone | Key Initiatives | Status |
| :--- | :--- | :--- | :--- |
| **Now (Shipped)** | **`v1.1.3` / `v1.1.4`** | `cached` daemon (agent removed), TUI renderer, rewritten FUSE/HTTP mount, multi-directory backups, new `pkg` updater, dirpack prefetcher, `prune -group-by` fix, −95% restore time & −40–66% RAM | Complete |
| **Next (In Progress)** | **`v1.2.0`** | Multi-source snapshots (spanning independent data origins), expanded MCP safety/tooling, continued UI & API refinements, `kloset v1.2.0` integration | Active (`v1.2.0-devel`) |
| **Later (Exploratory)** | **`v1.3+`** | Direct importer → exporter transfers (no Kloset staging), broader SaaS/cloud/DB connectors, richer observability/reporting integrations, automated benchmark regression gates in CI | Planned |

---

## Quickstart & Installation

### Quickstart

```sh
# Install (macOS, Linux)
brew install plakar

# Create a local repository
plakar at /var/backups create

# Back up a directory
plakar at /var/backups backup /etc

# List snapshots
plakar at /var/backups ls

# Verify integrity without restoring
plakar at /var/backups check

# Restore a snapshot (writes contents directly into /tmp/restore)
plakar at /var/backups restore -to /tmp/restore <snapshot-id>

# Restore a single file or directory
plakar at /var/backups restore -to /tmp/restore <snapshot-id>:/etc/ssh

# Open the built-in web UI
plakar at /var/backups ui
```

> **Note on restored paths:** `restore -to` writes the contents of the backed-up path directly into the target directory. Restoring a snapshot of `/etc` into `/tmp/restore` produces `/tmp/restore/hosts`, not `/tmp/restore/etc/hosts`.

### Back Up to S3

```sh
plakar pkg add s3
plakar store add mybucket location=s3://<endpoint>/<bucket> access_key=<key-id> secret_access_key=<secret>
plakar at @mybucket create
plakar at @mybucket backup /etc
```

Prebuilt packages require `plakar login`. Without an account, run `plakar pkg build s3` to build the open-source integration from source. See the [S3 integration guide](https://www.plakar.io/docs/community/v1.1.0/integrations/s3/).

### Distributed 3-2-1 Sync, Archives, Retention & Scheduling

```sh
# Synchronize local store to remote S3 store
plakar at /var/backups sync to @mybucket

# Export snapshot(s) as a self-contained .ptar archive
plakar ptar

# Retention dry-run (add -apply to execute; maintenance frees space after 7-day delay)
plakar at @mybucket prune -days 7 -per-day 1 -months 12 -per-month 1

# Schedule via cron (Plakar intentionally does not run as a daemon)
0 2 * * * /usr/local/bin/plakar at /var/backups backup /etc
```

### Installation Options

| Method | Command / Link |
| :--- | :--- |
| **Homebrew** | `brew install plakar` |
| **Debian / Ubuntu (apt)** | See the [installation guide](https://www.plakar.io/docs/community/v1.1.0/quickstart/installation/) |
| **Prebuilt Binaries** | https://www.plakar.io/download |
| **From Source (`go install`)** | `go install github.com/PlakarKorp/plakar@latest` *(includes Web UI)* |

> **Go version & Web UI build note:** [`go.mod`](./go.mod) targets **Go `1.26.10`**. Installing `@latest` includes the compiled Web UI. Building `main` (`@main` or `make`) serves a placeholder page for `plakar ui` unless you run `make ui` (Node.js 24+ and pnpm 10 required) before `make`.

---

## CLI Reference Summary

All `30` subcommands in [`subcommands/`](./subcommands/):

| Category | Commands |
| :--- | :--- |
| **Repository & Config** | `create`, `config`, `info`, `login`, `service`, `version`, `help` |
| **Backup & Recovery** | `backup`, `restore`, `archive`, `ptar`, `sync`, `dup` |
| **Inspect & Explore** | `ls`, `cat`, `diff`, `locate`, `digest`, `mount` |
| **Integrity & Lifecycle** | `check`, `diag`, `prune`, `maintenance`, `rm`, `repair` |
| **Servers, UI & Ecosystem** | `ui`, `server`, `cached`, `mcp`, `pkg` |

Full versioned documentation: https://www.plakar.io/docs/community · [Quickstart](https://www.plakar.io/docs/community/v1.1.0/quickstart/first-backup) · [Command Reference](https://www.plakar.io/docs/community/v1.1.0/references/commands) · [Integrations](https://www.plakar.io/integrations)

---

## Development, Web UI & MCP Server

### Core Build & Test

```sh
make            # build ./plakar binary
make test       # run go test ./...
make coverage   # statement coverage (excludes testing/ helpers)
gofmt -w .      # format modified Go files
go vet ./...    # static analysis check
```

### Engineering Guardrails ([AGENTS.md](./AGENTS.md))
- No `panic` outside `main` and `init`.
- Wrap errors with `%w` and context; handle an error or return it, never both.
- Every goroutine must have an owner that knows when it stops.
- No unbounded reads of untrusted input.
- Do not commit `ui/web/build` on `main` (release tags only).

### Web UI Development (`ui/web/src/`)

Requires **Node.js 24+** and **pnpm 10**:

```sh
# Terminal 1: Run Plakar API server
plakar ui -cors -addr localhost:30112 -no-spawn

# Terminal 2: Run UI dev server (http://localhost:3000)
cd ui/web/src
pnpm install
pnpm run dev      # other scripts: pnpm run build, pnpm run check
```

### MCP Server (`plakar mcp`)

Exposes backup inspection tools to AI agents using the [Model Context Protocol Go SDK](https://github.com/modelcontextprotocol/go-sdk). All write tools (`create_backup`, `restore_files`, `sync_snapshots`, `remove_snapshots`) are **disabled and unregistered by default** — enable only the exact capabilities needed via explicit flags.

---

## Releasing, Contributing & Community

### Release Process

Releases are cut from `release/vX.Y` branches and carry the built Web UI bundle (`make release-ui` must run on every release, including patch releases):

```sh
git switch release/vX.Y        # for vX.Y.0: git switch -c release/vX.Y main
# set version to "vX.Y.Z" in utils/utils.go
make release-ui
git commit -am "release vX.Y.Z"
git tag vX.Y.Z
git push origin release/vX.Y vX.Y.Z
```

### Contributing, Security & License

- **Contributing:** Read [CONTRIBUTING.md](./CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md).
- **Issues & Feature Requests:** https://github.com/PlakarKorp/plakar/issues
- **Security Reports:** See [SECURITY.md](./SECURITY.md) (`security@plakar.io`).
- **Changelog:** See [CHANGELOG.md](./CHANGELOG.md).
- **License:** [ISC License](./LICENSE) — Copyright (c) 2021 Gilles Chehade.

### Community

- [Discord](https://discord.gg/A2yvjS6r2C)
- [Reddit (`r/plakar`)](https://www.reddit.com/r/plakar/)
- [YouTube (`@PlakarKorp`)](https://www.youtube.com/@PlakarKorp)
