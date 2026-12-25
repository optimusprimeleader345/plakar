# VaultOps — Networking, TLS, Firewall & Reverse-Proxy Lab

This guide covers the **real networking and transport security mechanics** implemented in Plakar's HTTP store server ([`server/httpd/httpd.go`](../server/httpd/httpd.go) and [`subcommands/server/server.go`](../subcommands/server/server.go)), along with reproducible Linux networking, TLS, firewall, and troubleshooting commands.

---

## 1. Protocol & Hardening Architecture

`plakar at <repo> server` exposes a content-addressed REST API over HTTP or TLS:

| Method & Route | Purpose | Security & Protocol Controls |
| :--- | :--- | :--- |
| `GET /` | Return serialized repository `CONFIG` | Requires `Authorization: Bearer <token>` when `PLAKAR_SERVER_TOKEN` is set |
| `GET /resources/{resource}` | List `packfiles`, `states`, `locks`, `eccpackfiles`, `eccstates` | Strict resource allow-list (`400 Bad Request` on invalid type or flag) |
| `GET /resources/{resource}/{mac}` | Fetch resource or byte slice via `Range: bytes=<start>-<end>` | Validates 32-byte hex MAC; aborts stream via write deadline on mid-stream error |
| `PUT /resources/{resource}/{mac}` | Store resource body | **Append-only by default:** returns `409 Conflict` if overwriting non-lock resource |
| `DELETE /resources/{resource}/{mac}` | Delete resource | **Disabled by default:** returns `403 Forbidden` unless `-allow-delete` is set |

Built-in server protections verified in source:
- **Constant-time token comparison** (`crypto/subtle.ConstantTimeCompare`) prevents timing side-channels.
- **No CLI-flag secret leakage:** `PLAKAR_SERVER_TOKEN` and `PLAKAR_MOUNT_TOKEN` are read strictly from environment variables so they never appear in `ps`.
- **Slowloris / header abuse limits:** `ReadHeaderTimeout: 10s` and `MaxHeaderBytes: 64 KiB`.
- **Exposure warning:** Logs a warning when bound to a non-loopback address without `PLAKAR_SERVER_TOKEN`.

---

## 2. Generate a Local CA & TLS Server Certificate (`openssl`)

```sh
mkdir -p vaultops/certs
chmod 0700 vaultops/certs

# 1. Local Root CA
openssl req -x509 -newkey rsa:4096 -sha256 -days 365 -nodes \
  -keyout vaultops/certs/ca.key \
  -out vaultops/certs/ca.crt \
  -subj "/CN=VaultOps Local CA"

# 2. Server Key + CSR
openssl req -newkey rsa:2048 -nodes \
  -keyout vaultops/certs/server.key \
  -out vaultops/certs/server.csr \
  -subj "/CN=plakar-server"

# 3. Sign with Subject Alternative Names (SANs) for Docker DNS & loopback
cat > vaultops/certs/san.ext <<'EOF'
subjectAltName=DNS:plakar-server,DNS:localhost,IP:127.0.0.1
extendedKeyUsage=serverAuth
EOF

openssl x509 -req -in vaultops/certs/server.csr \
  -CA vaultops/certs/ca.crt -CAkey vaultops/certs/ca.key -CAcreateserial \
  -out vaultops/certs/server.crt -days 365 -sha256 \
  -extfile vaultops/certs/san.ext

chmod 0600 vaultops/certs/*.key
chmod 0644 vaultops/certs/*.crt
```

> Never commit `vaultops/certs/*.key` to Git. Store private keys in a restricted directory or secrets manager.

---

## 3. Linux Firewall Rules (Least Privilege)

Allow TCP port `9876` **only** from the trusted backup client subnet (`172.28.0.0/24` or your management VLAN):

### Using `ufw` (Ubuntu / Debian)
```sh
sudo ufw default deny incoming
sudo ufw allow from 172.28.0.0/24 to any port 9876 proto tcp comment 'VaultOps Plakar store'
sudo ufw status verbose
```

### Using `nftables` (RHEL / Debian / Modern Linux)
```nft
table inet vaultops {
    chain input {
        type filter hook input priority 0; policy drop;
        ct state established,related accept
        iifname "lo" accept
        ip saddr 172.28.0.0/24 tcp dport 9876 accept
    }
}
```

---

## 4. Optional Nginx TLS-Terminating Reverse Proxy

If terminating TLS at an edge proxy in front of a loopback-only `plakar server -listen 127.0.0.1:9876`:

```nginx
limit_req_zone $binary_remote_addr zone=vaultops_rl:10m rate=30r/s;

server {
    listen 443 ssl http2;
    server_name backup.internal;

    ssl_certificate     /etc/vaultops/certs/server.crt;
    ssl_certificate_key /etc/vaultops/certs/server.key;
    ssl_protocols       TLSv1.3 TLSv1.2;

    client_max_body_size 0; # packfiles can exceed default 1m limit
    proxy_buffering off;    # stream packfiles without disk staging

    location / {
        limit_req zone=vaultops_rl burst=60 nodelay;
        proxy_pass http://127.0.0.1:9876;
        proxy_set_header Host $host;
        proxy_set_header Authorization $http_authorization;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }
}
```

---

## 5. Verification & Network Troubleshooting Commands

```sh
# Confirm TLS handshake, protocol version & certificate chain
openssl s_client -connect 127.0.0.1:9876 -CAfile vaultops/certs/ca.crt </dev/null

# Verify missing auth returns 401 Unauthorized
curl -i --cacert vaultops/certs/ca.crt https://127.0.0.1:9876/

# Verify valid Bearer token returns 200 OK
curl -i --cacert vaultops/certs/ca.crt \
  -H "Authorization: Bearer ${PLAKAR_SERVER_TOKEN}" \
  https://127.0.0.1:9876/

# Verify append-only immutability: DELETE without -allow-delete returns 403 Forbidden
curl -i -X DELETE --cacert vaultops/certs/ca.crt \
  -H "Authorization: Bearer ${PLAKAR_SERVER_TOKEN}" \
  "https://127.0.0.1:9876/resources/packfiles/$(printf '0%.0s' {1..64})"

# Inspect listening sockets & owning process on Linux
ss -tulpn | grep 9876

# Capture TLS handshake / TCP resets on loopback
sudo tcpdump -i lo port 9876 -nn
```
