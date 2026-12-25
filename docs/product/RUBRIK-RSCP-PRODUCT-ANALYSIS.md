# Product Analysis: Rubrik Security Cloud – Private (RSC-P)

**Focus:** Air-Gapped Users, Supportability Pain Points & a Proposal for Self-Service Diagnostics  
**Scope:** Written solely from **publicly available Rubrik product documentation and announcements** (no internal data assumed).

---

## 1. Product Overview

**Rubrik Security Cloud – Private (RSC-P)** brings Rubrik's cyber-resilience control plane inside a customer's strict security perimeter — targeting **dark sites, sovereign clouds, and air-gapped environments**. Unlike cloud-hosted SaaS RSC, RSC-P operates with **zero external internet dependency or outbound telemetry after initial registration**, keeping data and metadata fully under local jurisdictional control.

| Dimension | Public RSC-P Capabilities |
| :--- | :--- |
| **Deployment Form Factors** | Dedicated hardened physical appliances (e.g., R7K dark-site series), VM form factor (e.g., VMware vSphere/ESXi), and sovereign/private cloud tenants |
| **Security & Compliance Posture** | DISA STIG-based image hardening, FIPS 140-3 cryptographic modules, KMIP-compliant customer-controlled key management, Common Criteria EAL2+ / CMMC Level 2 / DoDIN APL alignment |
| **Core Workloads** | Immutable Zero-Trust backups, petabyte-scale unstructured data protection, local threat analytics / anomaly detection, and identity (Active Directory) recovery |

## 2. Primary Users & Jobs-to-be-Done

1. **Dark-Site / Sovereign Backup Admin:** *Keep backups, upgrades, and restores healthy inside a disconnected perimeter with minimal vendor contact.*
2. **Security / ISSO Approver:** *Verify zero sensitive data, topology details, or credentials leave the enclave during support escalations.*
3. **Platform / Infrastructure SRE:** *Quickly isolate whether a failure originates in the RSC-P control plane, hypervisor (ESXi), KMIP key server, AD/MFA, or storage path.*
4. **Vendor Support Engineer (Asynchronous):** *Diagnose complex customer incidents accurately from sanitized, one-way-transferred evidence without a live remote tunnel.*

## 3. Core Pain Points (The "Air-Gap Diagnostic Paradox")

1. **Blocked Support Tunnels & Telemetry:** Standard SaaS RSC allows read-only support tunnels and automated telemetry; air-gapped RSC-P forbids inbound access and outbound callbacks, turning routine triage into slow back-and-forth bundle transfers that inflate **Time-to-Resolution (TTR)**.
2. **Data-Exfiltration Review Bottlenecks:** Exporting raw log bundles requires manual inspection, redaction, and security/legal sign-off before crossing the air gap — creating friction between urgency and compliance.
3. **Non-Functional Cloud Diagnostics:** Cloud-dependent utilities (CDN speed checks, cloud API latency monitors, cross-tenant anomaly baselines) cannot operate in disconnected enclaves, pushing admins back to fragmented CLI logs.
4. **Opaque Local Dependency Failures:** Isolating root causes across layered local dependencies (control plane ↔ hypervisor ↔ KMIP ↔ AD/MFA ↔ storage) is slow without a unified local health graph.
5. **High-Stakes Offline Upgrades:** Staging patches manually without automated cloud rollback or preflight checks raises the cost of missed prerequisites (disk headroom, cert expiration, cluster compatibility).

---

## 4. Proposal: Zero-Egress Self-Service Diagnostics ("RSC-P Local Doctor")

Build a **100% offline, deterministic-first diagnostics workflow** embedded directly inside RSC-P:

```mermaid
flowchart LR
    Checks["1. Local Dependency Checks (Control Plane, ESXi, KMIP, AD/MFA, Certs, Storage)"] --> Triage["2. Guided Local Remediation (Playbooks + Cited Log Lines)"]
    Triage --> Redact["3. Deterministic Redactor (Strip Hostnames, IPs, Secrets, User IDs)"]
    Redact --> Review["4. ISSO Preview & Approval (Human Diff + Policy Gate)"]
    Review --> Export["5. Signed Offline Bundle (SHA-256 Manifest + Ticket ID)"]
```

### Key Capabilities (Phased)
- **Phase 1 — Local Preflight & Health Graph (Deterministic):** One-click check across certificate expiry, NTP skew, KMIP reachability, AD/LDAP bind, hypervisor latency, disk headroom, and upgrade prerequisites. Every failure links directly to a **runbook step and exact local log line**.
- **Phase 2 — Compliance-Safe Export Preview (Redaction Gate):** Automatically strips/tokenizes secrets, IPs, FQDNs, and usernames, then renders a **human-inspectable diff preview** so the ISSO can verify and approve export in minutes rather than hours. Outputs a checksummed, ticket-tagged archive.
- **Phase 3 — Optional On-Prem Diagnostic Assistant (Quality-Gated):** Summarizes redacted local logs *only inside the customer's enclave* using an approved local LLM — strictly grounded in cited check outputs, refusing ungrounded root-cause guesses, with deterministic fallback.

## 5. Success Metrics & Guardrails

| Metric Type | Metric | Target / Direction |
| :--- | :--- | :--- |
| **Primary Outcome** | Self-Service Resolution Rate (% incidents resolved without opening a vendor ticket) | Increase vs baseline |
| **Primary Outcome** | Median TTR on Escalated Air-Gapped Tickets | Decrease (fewer round-trip log requests) |
| **Friction Metric** | Median ISSO Review Time for Outbound Diagnostic Bundles | Decrease via automated redaction diff |
| **Safety Guardrail** | Unintended Sensitive-Data Leaks in Exported Bundles | **0** (hard release blocker) |
| **AI Quality Guardrail** | Grounded Citation Accuracy (Phase 3 local assistant) | Reject answers lacking cited log/check IDs |

## 6. Key Risks & Explicit Non-Goals

- **Risks:** Over-redaction stripping the root cause (mitigated by reversible customer-side token mapping table kept strictly inside the enclave); false confidence from an ungrounded local LLM (mitigated by deterministic-first checks + citation gate).
- **Non-Goals:** No inbound support tunnels, no outbound telemetry, and no auto-remediation that mutates production clusters without explicit admin approval.

---

## Public Sources Referenced
- [Rubrik Security Cloud – Private (RSC-P) overview & public-sector/sovereign materials](https://www.rubrik.com) *(R7K dark-site appliance, VM form factor, STIG hardening, FIPS 140-3, KMIP, Common Criteria EAL2+, zero external connectivity after registration)*
- [Rubrik Support & Troubleshooting Documentation](https://www.rubrik.com) *(diagnostic bundles, support tunnels, and RSC cloud-based diagnostic tools)*

*Note: Specific internal Rubrik metrics, roadmaps, and unreleased capabilities are intentionally excluded. All product details above derive from publicly accessible materials.*
