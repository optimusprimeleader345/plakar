# VaultOps — Air-Gapped & Cold-Vault Backup/Recovery Runbook

This runbook defines a **zero-internet, air-gapped backup, verification, transport, and recovery workflow** using Plakar's immutable **Kloset** store, self-contained **`.ptar`** archives ([`subcommands/ptar/ptar.go`](../subcommands/ptar/ptar.go)), and offline **Signify** signature verification ([`signify/`](../signify/)).

> **Why Plakar fits air-gapped environments:** No phone-home telemetry, no SaaS control plane, no mandatory `plakar.io` login (`plakar pkg build` builds open-source connectors offline from vendored source), and full end-to-end encryption + verification using only local compute and the repository passphrase.

---

## 1. Zone Isolation Architecture

```mermaid
flowchart LR
    subgraph Online["Zone A: Production / Online Network"]
        Prod["Production Linux Hosts / Docker"]
        HotStore["Hot Local Kloset Store"]
        Export["plakar ptar -o vault.ptar -k HotStore"]
        Manifest["SHA-256 Chain-of-Custody Manifest"]
    end

    subgraph Transfer["Air Gap (One-Way Transfer Boundary)"]
        Media["Encrypted Removable Media / Write-Once Optical"]
    end

    subgraph ColdVault["Zone B: Air-Gapped Cold Vault (No NIC / Zero Internet)"]
        VerifyIn["Offline sha256sum -c + plakar check"]
        ColdStore["Immutable Offline Kloset Vault"]
        RestoreTest["Isolated Clean-Room Restore Drill"]
    end

    Prod --> HotStore
    HotStore --> Export
    Export --> Manifest
    Export --> Media
    Manifest --> Media
    Media -->|"Physical transfer only"| VerifyIn
    VerifyIn --> ColdStore
    ColdStore --> RestoreTest
```

---

## 2. Pre-Staging (Before Disconnecting the Vault)

On a trusted build workstation with network access, prepare and sign/hash everything the offline vault needs:

1. **Pin binary & checksum:** Download the static Linux binary release + checksums (or build with `CGO_ENABLED=0 go build -trimpath -o plakar .`).
2. **Optional integrations without `plakar.io`:** Use `plakar pkg build <integration>` or package verified `.ptar` plugins with their Signify public keys (verify offline against `signify/` — avoid `-allow-unsigned`).
3. **Record SHA-256 hashes** of binaries, docs, and runbooks onto the transfer media.
4. **Split-custody passphrase management:** Because Plakar has **zero key escrow/backdoor**, store the `>= 80`-bit repository passphrase using offline dual custody (e.g., Shamir split or sealed physical envelopes in separate safes).

---

## 3. Export Procedure (Zone A — Online / Hot Site)

```sh
# Load passphrase from restricted 0600 file (never pass on CLI argv)
set -a && source /etc/vaultops/plakar.env && set +a

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_DIR="/mnt/transfer/${STAMP}"
mkdir -p "${OUT_DIR}"
chmod 0700 "${OUT_DIR}"

# 1. Verify hot store BEFORE exporting
plakar at /var/backups/kloset check

# 2. Export self-contained, encrypted, deduplicated .ptar archive
plakar ptar -o "${OUT_DIR}/vaultops-${STAMP}.ptar" -k /var/backups/kloset

# 3. Generate chain-of-custody SHA-256 manifest
(cd "${OUT_DIR}" && sha256sum "vaultops-${STAMP}.ptar" > SHA256SUMS)

# 4. Sync filesystem buffers before unmounting removable media
sync
```

> **Direct archive alternative** (when backing up a directory straight to `.ptar`):
> ```sh
> plakar ptar -o "${OUT_DIR}/etc-${STAMP}.ptar" /etc
> ```

---

## 4. Ingest & Offline Verification Procedure (Zone B — Air-Gapped Cold Vault)

On the **air-gapped** host (verify network interfaces are physically disconnected or disabled — e.g., `ip link` shows no active route):

```sh
# 1. Confirm no outbound network route exists (air-gap sanity check)
ip route show || true

# 2. Verify physical transfer integrity BEFORE touching the vault
cd /mnt/readonly-media/20261225T020000Z
sha256sum -c SHA256SUMS

# 3. Copy archive into local immutable cold-vault storage
cp -n vaultops-*.ptar /srv/cold-vault/archives/
chmod 0444 /srv/cold-vault/archives/vaultops-*.ptar

# 4. Independently verify encrypted contents with zero internet
export PLAKAR_PASSPHRASE="$(cat /run/secrets/vaultops-passphrase)"
plakar at /srv/cold-vault/archives/vaultops-*.ptar check

# 5. Clean-room restore smoke test into a temporary directory
RESTORE_DIR="$(mktemp -d /tmp/airgap-restore-XXXXXX)"
SNAP_ID="$(plakar at /srv/cold-vault/archives/vaultops-*.ptar ls | awk 'NR==1 {print $2}')"
plakar at /srv/cold-vault/archives/vaultops-*.ptar restore -to "${RESTORE_DIR}" "${SNAP_ID}"
```

*After confirming the restore test, securely remove `${RESTORE_DIR}` if it contained sensitive plaintext, and log the operator, timestamp, media serial ID, archive SHA-256, and `check` exit code in an offline custody ledger.*

---

## 5. Offline Disaster Recovery Checklist

- [ ] Confirm transfer media checksum passes (`sha256sum -c SHA256SUMS`).
- [ ] Confirm dual-custody passphrase retrieval without writing it to shell history (`set +o history` or `0600` file).
- [ ] Verify air-gapped archive integrity (`plakar check` exit code `0`).
- [ ] Restore into a clean, isolated target (`plakar restore -to <clean-dir>`) — never overwrite a forensic host directly.
- [ ] Validate restored application configs, database dumps, and file hashes before reconnecting services to production.
- [ ] Log measured **RTO** (media-in to verified restore) and **RPO** (latest snapshot timestamp vs incident timestamp).
- [ ] Rotate any secrets/tokens that may have been compromised in the triggering incident before bringing services online.

---

## 6. Operational Security Controls

| Threat | Air-Gapped Control |
| :--- | :--- |
| **Ransomware propagation** | Physical air gap + `0444` read-only archive permissions + no inbound/outbound routes |
| **Bit-rot / silent media corruption** | `SHA256SUMS` at transfer + keyed BLAKE3 / AES-256-GCM-SIV verification via `plakar check` |
| **Hostile / modified archive** | Zero-trust AEAD decryption rejects altered ciphertext; restore confines paths inside `-to DIR` |
| **Lost or stolen transfer media** | All data and metadata are encrypted client-side before export; media holds ciphertext only |
| **Compromised plugin binary** | Offline `signify/` public-key verification enforced before plugin installation |
