#!/usr/bin/env bash
# VaultOps — Automated Backup, Tamper-Detection & Clean-Room DR Drill
#
# Demonstrates verifiable evidence for:
#   - Zero-trust encrypted backup creation (80-bit+ entropy passphrase)
#   - Independent cryptographic verification (`plakar check`)
#   - Active tamper / bit-rot detection on a corrupted store copy
#   - Clean-room restore + byte-for-byte SHA-256 verification
#   - Measured backup / check / restore durations (RTO baseline)
#
# Usage:
#   chmod +x vaultops/dr-drill.sh
#   PLAKAR_BIN=plakar ./vaultops/dr-drill.sh

set -euo pipefail

PLAKAR_BIN="${PLAKAR_BIN:-plakar}"
WORKDIR="$(mktemp -d -t vaultops-dr-XXXXXX)"
REPORT_PATH="${REPORT_PATH:-${WORKDIR}/dr-report.json}"

# Ephemeral high-entropy passphrase (>= 80 bits required by subcommands/create/create.go)
export PLAKAR_PASSPHRASE="${PLAKAR_PASSPHRASE:-VaultOps!DR-Drill#2026-$(date +%s)-Entropy99}"

cleanup() {
    local exit_code=$?
    if [[ "${KEEP_WORKDIR:-0}" != "1" ]]; then
        rm -rf "${WORKDIR}"
    else
        echo "[INFO] Preserved drill workspace: ${WORKDIR}"
    fi
    exit "${exit_code}"
}
trap cleanup EXIT

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "[ERROR] Missing required command: $1" >&2
        exit 127
    fi
}

now_ms() {
    if date +%s%3N >/dev/null 2>&1 && [[ "$(date +%s%3N)" != *N ]]; then
        date +%s%3N
    else
        echo "$(( $(date +%s) * 1000 ))"
    fi
}

require_cmd "${PLAKAR_BIN}"
require_cmd sha256sum

SRC_DIR="${WORKDIR}/source"
STORE_DIR="${WORKDIR}/store"
CORRUPT_STORE_DIR="${WORKDIR}/store-corrupt"
RESTORE_DIR="${WORKDIR}/restore"
MANIFEST="${WORKDIR}/SHA256SUMS"

mkdir -p "${SRC_DIR}/configs" "${SRC_DIR}/data" "${RESTORE_DIR}"

echo "[1/6] Generating deterministic sample dataset & SHA-256 baseline..."
printf 'app=vaultops\nenv=drill\ntls=required\n' > "${SRC_DIR}/configs/app.env"
printf 'server_tokens off;\nclient_max_body_size 10m;\n' > "${SRC_DIR}/configs/proxy.conf"
dd if=/dev/zero bs=1024 count=256 2>/dev/null | tr '\0' 'A' > "${SRC_DIR}/data/payload.bin"
chmod 0640 "${SRC_DIR}/configs/app.env"

(cd "${SRC_DIR}" && find . -type f | sort | xargs sha256sum > "${MANIFEST}")
echo "      Baseline files: $(wc -l < "${MANIFEST}")"

echo "[2/6] Creating encrypted Kloset store..."
"${PLAKAR_BIN}" at "${STORE_DIR}" create

echo "[3/6] Running backup & measuring duration..."
t0="$(now_ms)"
"${PLAKAR_BIN}" at "${STORE_DIR}" backup -no-progress "${SRC_DIR}"
t1="$(now_ms)"
BACKUP_MS="$(( t1 - t0 ))"

SNAP_ID="$("${PLAKAR_BIN}" at "${STORE_DIR}" ls | awk 'NR==1 {print $2}')"
if [[ -z "${SNAP_ID}" ]]; then
    echo "[ERROR] Could not parse snapshot ID from 'plakar ls'" >&2
    exit 1
fi
echo "      Snapshot ID: ${SNAP_ID} (${BACKUP_MS} ms)"

echo "[4/6] Running independent cryptographic verification (plakar check)..."
t0="$(now_ms)"
"${PLAKAR_BIN}" at "${STORE_DIR}" check
t1="$(now_ms)"
CHECK_MS="$(( t1 - t0 ))"
CHECK_STATUS="PASS"
echo "      Clean store check: ${CHECK_STATUS} (${CHECK_MS} ms)"

echo "[5/6] Simulating storage tampering / bit-rot on store copy..."
cp -a "${STORE_DIR}" "${CORRUPT_STORE_DIR}"
PACKFILE="$(find "${CORRUPT_STORE_DIR}" -type f -path '*/packfiles/*' | head -n 1 || true)"
TAMPER_DETECTED="SKIPPED"
if [[ -n "${PACKFILE}" ]]; then
    # Flip bytes inside a copied packfile to simulate silent disk corruption or tampering
    printf '\xff\x00\xff\x00' | dd of="${PACKFILE}" bs=1 seek=32 conv=notrunc status=none
    if "${PLAKAR_BIN}" at "${CORRUPT_STORE_DIR}" check >/dev/null 2>&1; then
        echo "[FAIL] Corrupted packfile was NOT detected by plakar check!" >&2
        exit 1
    else
        TAMPER_DETECTED="PASS"
        echo "      Tamper detection: PASS (plakar check rejected corrupted packfile)"
    fi
else
    echo "      [WARN] No packfile located under ${CORRUPT_STORE_DIR}; skipping corruption flip"
fi

echo "[6/6] Performing clean-room restore & byte-for-byte SHA-256 verification..."
t0="$(now_ms)"
"${PLAKAR_BIN}" at "${STORE_DIR}" restore -to "${RESTORE_DIR}" "${SNAP_ID}"
t1="$(now_ms)"
RESTORE_MS="$(( t1 - t0 ))"

(cd "${RESTORE_DIR}" && sha256sum -c "${MANIFEST}")
RESTORE_STATUS="PASS"
echo "      Restore verification: ${RESTORE_STATUS} (${RESTORE_MS} ms)"

cat > "${REPORT_PATH}" <<EOF
{
  "drill": "vaultops-dr-verification",
  "timestamp_utc": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "snapshot_id": "${SNAP_ID}",
  "backup_duration_ms": ${BACKUP_MS},
  "check_duration_ms": ${CHECK_MS},
  "restore_duration_ms": ${RESTORE_MS},
  "clean_check_status": "${CHECK_STATUS}",
  "tamper_detection_status": "${TAMPER_DETECTED}",
  "restore_sha256_status": "${RESTORE_STATUS}"
}
EOF

echo ""
echo "=== VaultOps DR Drill Summary ==="
cat "${REPORT_PATH}"
