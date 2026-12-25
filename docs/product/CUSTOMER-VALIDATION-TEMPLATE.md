# VaultOps — Customer Validation & Discovery Kit

> **Honesty Rule:** Never fabricate interviews or quotes. Replace the `PENDING` cells below **only** after speaking with real IT, system, backup, or security administrators.

**Target Sample:** `3–5` real practitioners (university sysadmins, IT interns, alumni SREs, or LinkedIn contacts managing backups, Linux VMs, cloud storage, or compliance).

---

## 1. Short Outreach Message (LinkedIn / Email / Senior Referral)

> *"Hi [Name] — I'm working on a student product/engineering project around backup verification and disaster recovery (VaultOps, built on open-source Plakar). I'm not selling anything — just trying to understand how real IT/sysadmin teams verify that backups actually restore cleanly. Would you have 10–15 minutes this week for 5 quick questions about your workflow?"*

---

## 2. Non-Leading Discovery Questions (Mom Test Style)

Ask about **past behavior**, not hypotheticals ("Would you use X?"):

1. **Current setup:** *"Walk me through the last time you had to restore a file, VM, or database — what tool were you using, and how did it go?"*
2. **Verification habit:** *"How do you know today that last night's backup isn't silently corrupted or missing files?"*
3. **Failure story:** *"When was the last time a backup or restore failed unexpectedly? What broke, and how long did it take to notice?"*
4. **Ransomware / immutability:** *"If a production host or admin account got compromised today, what stops an attacker from deleting your backups?"*
5. **Network / air-gapped constraints:** *"Do you operate any environments where backups or diagnostics can't leave the network (on-prem, regulated, or air-gapped)? What makes troubleshooting harder there?"*
6. **Alerting & ownership:** *"Who gets paged when a backup fails — and what's the most annoying false positive or blind spot?"*
7. **Tooling pain:** *"If you could eliminate one manual step in your recovery-readiness routine, which one wastes the most time?"*
8. **AI inside the perimeter:** *"Would you trust a local/offline AI assistant to inspect backup logs inside your network? What would it need to prove before you trusted it?"*

---

## 3. Interview Log (`PENDING` — Fill Only After Real Interviews)

| # | Role / Context (Anonymized) | Date | Current Backup Tool | How They Verify Recovery | Biggest Pain Point / Quote | Status |
| :---: | :--- | :--- | :--- | :--- | :--- | :---: |
| 1 | `PENDING` | `YYYY-MM-DD` | — | — | — | `PENDING` |
| 2 | `PENDING` | `YYYY-MM-DD` | — | — | — | `PENDING` |
| 3 | `PENDING` | `YYYY-MM-DD` | — | — | — | `PENDING` |
| 4 | `PENDING` | `YYYY-MM-DD` | — | — | — | `PENDING` |
| 5 | `PENDING` *(optional)* | `YYYY-MM-DD` | — | — | — | `PENDING` |

---

## 4. Synthesis & Product Decision Impact

Fill this section once `3–5` interviews are complete:

### Top 3 Recurring Patterns
1. `PENDING — e.g., X of N admins said...`
2. `PENDING`
3. `PENDING`

### What Surprised Me (Assumptions Invalidated)
- *Assumption before interviews:* `PENDING`
- *What practitioners actually said:* `PENDING`

### Concrete Product Change Made to [`VAULTOPS-PRD.md`](./VAULTOPS-PRD.md)
| Before Interviews | After Interviews | Reason / Evidence |
| :--- | :--- | :--- |
| `PENDING` | `PENDING` | `PENDING (Interview #)` |

### Truthful Resume Bullet Template
> *"Interviewed **[N]** IT/systems administrators on recovery readiness and verification workflows; reprioritized **[Feature X]** over **[Feature Y]** in the VaultOps PRD because **[specific finding]**."*
