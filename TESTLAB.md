# Crypto Test Lab — acceptance environment (spec section 9)

Purpose: measure detection precision and recall against KNOWN assets
before any enterprise pilot. Build the lab first, sell second.

## Lab compose (target state for Milestone 2 validation)

Deliberately weak and deliberately strong services, run on an isolated
host or VM network:

| Container / service | Configuration | Expected finding |
|---|---|---|
| nginx-a | RSA-2048 cert, TLS 1.3 only, X25519MLKEM768 enabled | PQ available; Shor-vulnerable key (MEDIUM) |
| nginx-b | RSA-1024 cert, TLS 1.2 only, 3DES enabled | HIGH: broken suite + small key |
| nginx-c | ECDSA P-256, TLS 1.3, classical groups only | PQ missing (MEDIUM) |
| openssh-a | KexAlgorithms group14-sha1, HostKey ssh-rsa | HIGH: legacy SSH |
| openssh-b | curve25519-sha256 + sntrup761x25519 hybrid | clean |
| openssl-1.1 host | libssl.so.1.1 on disk | HIGH: EOL library |
| expired-cert host | notAfter in the past | HIGH: expired |
| self-signed host | subject == issuer | MEDIUM finding (0.2 rule) |

## 0.1 acceptance results (already runnable)

| Test | Required result | Status |
|---|---|---|
| Catalogue: RSA/EC = Shor-vulnerable, ML-KEM = category 3+ | pass | 20/20 unit tests |
| Fixture cert parse (RSA-2048, sha256, 5-day validity) | key_alg RSA, bits 2048, days_left < 6 | pass |
| sshd_config parse incl. modifier rejection | exact algorithm lists | pass |
| CBOM 1.7 export | validates against bom-1.7.schema.json | pass (3 real outputs) |
| Local scan on Debian 13 | 148 certs, 13 libs, 557 ms | pass (measured) |
| Remote PQ discrimination | cipherst0ne.co.za=none, google.com=X25519MLKEM768 | pass (live evidence) |
| Unreachable endpoint | no finding, no crash, scan continues | pass |
| License reject (Python edition, same design) | tampered signature refused | pass (Enterprise edition test) |

## To measure next (before Milestone 3 sign-off)

- precision/recall per discovery method against the lab manifest
- CPU/RAM ceiling with cgroup limits (spec: documented budgets)
- scan duration vs. certificate-store size (100 / 1k / 10k certs)
- PQ probe false-negative rate against a TLS-1.3 endpoint with groups
  deliberately pinned (s_client timeout handling review)

## Ground rules

- Lab traffic stays on loopback / RFC 5737 ranges or owned VMs.
- No exploitation tooling - the scanner observes, never attacks.
- Every lab run keeps raw scan.json so findings trace to evidence.
