# Architecture — CipherScan 0.1 → CipherScan Enterprise

How the 0.1 prototype maps onto the approved specification, and what
changes at each milestone. Reality-first: every spec module below is
marked BUILT (in this tree), PARTIAL (evidenced but reduced), or NEXT
(not in 0.1).

## Crate layout (spec section 14, trimmed to what compiles today)

```
cipherscan-rs/
├── Cargo.toml                     workspace
├── crates/
│   ├── ciphercore/                == CipherCore (spec section 2)
│   │   ├── model.rs               internal asset model (spec section 3 table)
│   │   ├── catalogue.rs           algorithm catalogue = Cipherst0ne intelligence
│   │   ├── sysinfo.rs             system + package discovery      [BUILT]
│   │   ├── libraries.rs           library-engine                   [BUILT]
│   │   ├── certificates.rs        certificate-engine               [BUILT]
│   │   ├── tls_probe.rs           tls-inspector (+PQ probe)        [BUILT]
│   │   ├── ssh_probe.rs           ssh-inspector                    [PARTIAL]
│   │   ├── rules.rs               rule-engine                      [BUILT]
│   │   ├── cbom.rs                cbom-engine (CycloneDX 1.7)      [BUILT]
│   │   └── report.rs              report-engine                    [BUILT]
│   └── tests/fixtures/            lab fixtures for unit tests
├── applications/
│   └── cipher-cli/                == cipher-cli                    [BUILT]
├── packaging/deb/                 [BUILT - dpkg-deb, CLI only]
└── docs/
```

Spec modules deliberately NOT faked in 0.1:

| Spec module | Status | First lands in |
|---|---|---|
| runtime-monitor (eBPF/Aya) | NEXT | Milestone 2 |
| asset-correlator (cross-method) | NEXT | Milestone 3 (needs node+network overlap) |
| network-engine (CIDR sweep service) | NEXT | Milestone 2 (prototype logic exists in the Python v0.1 engine) |
| risk-engine / pqc-engine split | PARTIAL — rules.rs + catalogue.rs carry 0.1 duties | Milestone 4 |
| migration-engine | NEXT | Milestone 6 |
| licence-engine | NEXT (design proven in the Python Enterprise edition: Ed25519 offline licences) | Milestone 7 |
| cipher-agent service + Control | NEXT | Milestones 5-6 |

## The five product questions → engine paths

1. *What cryptography exists?* — libraries + packages + certs + sshd +
   live handshakes → `Discovery` model.
2. *Where is vulnerable crypto used?* — findings carry `evidence` strings
   bound to file paths / endpoint:port / certificate fingerprints.
3. *How serious?* — rule severities; quantum findings are MEDIUM
   dependencies, classical breakage is HIGH; never conflated.
4. *What to migrate to?* — catalogue migration_target per algorithm
   (FIPS 203/204/205), surfaced in CBOM properties, findings and report.
5. *Is migration verified?* — 0.2+: re-scan diff against `first_observed`
   / `migration_status` asset fields (schema fields reserved now).

## Dependency register (audit before each release)

| Crate | Version | Licence | Why |
|---|---|---|---|
| rustls (ring) | 0.23 | Apache-2.0/ISC/MIT | native TLS client |
| x509-parser | 0.16 | MIT/Apache-2.0 | pure-Rust X.509 |
| pem | 3 | MIT | PEM framing |
| serde / serde_json | 1 | MIT/Apache-2.0 | CBOM serialisation |
| sha2 | 0.10 | Apache-2.0/MIT | fingerprints |
| time | 0.3 | MIT/Apache-2.0 | RFC3339 validity stamps |
| chrono | 0.4 | MIT/Apache-2.0 | scan timestamps |
| clap | 4 | MIT/Apache-2.0 | CLI |
| openssl (system, optional) | >= 3.5 | OpenSSL/Apache-2.0 | PQ group probing — DISCLOSED, replaced by native rustls PQ in 0.2 |

## Milestone reality check (spec section 10)

The 8-milestone / 20-week plan is a staffed-team estimate. With
AI-assisted development the order holds but the calendar compresses on
Milestones 1-3 and stretches on 5-8 (packaging, security review, pilot).
Do not promise enterprise release dates before the test lab (TESTLAB.md)
reports precision/recall numbers.
