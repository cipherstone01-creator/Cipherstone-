# CipherScan 0.1 — Native Linux Cryptographic Discovery

Proprietary **Cipherst0ne (Pty) Ltd** software. Rust-native. Offline. Zero
third-party scanners in the discovery path.

This is the first working prototype from the CipherScan Enterprise
engineering programme (specification sections 11 and 14): the scanner
comes first, because a dashboard over inaccurate discovery is worthless.

## What 0.1 actually does (measured, not claimed)

| Capability | Status | Evidence path |
|---|---|---|
| Linux system inventory | works | `/etc/os-release`, `/proc/sys/kernel/osrelease`, `std::env::consts::ARCH` |
| Crypto package inventory | works | dpkg `/var/lib/dpkg/status` parsing (rpm: reported unsupported in 0.1) |
| Crypto library discovery | works | soname walk of standard lib dirs + embedded version string read from the `.so` bytes (no shell) |
| Certificate discovery | works | PEM walk of standard trust stores, pure-Rust X.509 parse (x509-parser), SHA-256 fingerprint, dedupe by DER |
| TLS endpoint inspection | works | native rustls (ring) handshake, verification intentionally disabled for inventory, negotiated version + IANA suite + peer cert fingerprint |
| Post-quantum key-group probing | works, via system `openssl s_client` | X25519MLKEM768, MLKEM768/1024, SecP*MLKEM768 — **disclosed dependency**, native rustls PQ negotiation planned for 0.2 |
| SSH discovery | works, config + banner | `sshd_config` algorithm directives (Include not followed, +/-/^ modifiers dropped — recorded, not faked) + RFC 4253 remote banner |
| Asset classification | works | internal algorithm catalogue: classical level, NIST quantum level 0-6, Shor flag, FIPS 203/204/205 migration target |
| Findings | works | rule engine with the weakness-vs-exploitation distinction enforced in wording and scoring |
| CBOM export | works, schema-validated | CycloneDX **1.7** (ECMA-424 2nd ed.): `cryptoProperties.oid`, certificate fingerprint/serial/state, protocol `type: ssh` |
| HTML report | works | single offline file, no external assets |
| .deb packaging | works | `dpkg-deb` package ships the binary; no service in 0.1 |

## Install / build

```bash
# from source (Rust 1.75+)
cargo build --release
./target/release/cipherscan scan local
./target/release/cipherscan scan host example.co.za --port 443

# from package
sudo dpkg -i cipherscan_0.1.0_amd64.deb
cipherscan scan local --outdir /tmp/first-scan
```

No PC? Building without a computer (prebuilt .deb, GitHub Actions
from your phone, VPS-as-compile-box): see `docs/BUILDING-WITHOUT-A-PC.md`.
CI runs the same `packaging/build-deb.sh`, so builds are reproducible.

Outputs land in `--outdir` (default `cipherscan-out/`):
`scan.json` (full raw evidence), `cbom.json` (CycloneDX 1.7),
`report.html` (offline view).

## Measured baseline (this sandbox, Debian 13)

- local scan: 557 ms — 148 certificates, 13 crypto libraries, 1 SSH config
- remote TLS+PQ scan: ~3.2 s per endpoint (6 PQ group probes + base handshake)
- cipherst0ne.co.za: TLSv1.3 / AES-128-GCM, PQ **none accepted** → MEDIUM finding
- google.com: TLSv1.3 / AES-256-GCM, PQ **X25519MLKEM768 + MLKEM1024** → clean
- test suite: 20 unit tests (catalogue, parsers, rules, CBOM structure)
- CBOM validation: all outputs pass official bom-1.7.schema.json

These are sandbox measurements on one host — not performance claims for
enterprise hardware. The spec's own rule applies: benchmark against the
test lab before promising scan budgets (docs/TESTLAB.md).

## What 0.1 does NOT do (honest boundaries)

- No eBPF runtime monitoring (Milestone 2+, Aya-based)
- No agent fleet / mTLS node registration / Control server (Milestone 5+)
- No PostgreSQL backend — 0.1 is file-out CLI (SQLite lands with the agent)
- No SSH2 algorithm negotiation probing (banner + local config only)
- No rpm inventory, no sshd Include resolution, no source-code scanning
- PQ probing needs system OpenSSL >= 3.5; without it the probe is marked
  `skipped`, never guessed
- The 20-week / 8-milestone programme needs a staffed team; 0.1 is the
  seed an AI-assisted + human team grows from — see docs/ARCHITECTURE.md

## The core distinction (enforced in code)

Discovering RSA-2048 produces `CERT-QUANTUM-VULNERABLE-KEY`, severity
MEDIUM, wording: *"quantum-vulnerable dependency - NOT evidence of
compromise or of an exploitable vulnerability today"*. Broken things
(SHA-1 signatures, expired certs, EOL OpenSSL, SHA-1 SSH KEX) grade HIGH
and say "broken classically today". The scanner never conflates the two.

## Proprietary notice

Copyright 2026 Cipherst0ne (Pty) Ltd. All rights reserved. The internal
asset model, algorithm catalogue, rule set and correlation logic are the
commercial asset; CBOM interchange is the open CycloneDX 1.7 standard.
Third-party dependencies (rustls, x509-parser, pem, serde, sha2, chrono,
time, clap) are Apache/MIT - audit register maintained in docs/.
