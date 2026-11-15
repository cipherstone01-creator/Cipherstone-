# Building CipherScan without a PC

You do not need a computer to build or use CipherScan. You need one
Linux machine somewhere - the phone is only the remote control.

## Path 1 - Do not build at all (use the shipped .deb)

The package `cipherscan_0.1.0_amd64.deb` is already built and tested.
From your phone:

1. Download the .deb (browser or chat attachment).
2. Copy it to any Ubuntu/Debian machine you control - an existing
   server is fine: SFTP app (Termius, Yafc) or
   `scp` from a terminal app.
3. On that machine: `sudo dpkg -i cipherscan_0.1.0_amd64.deb`
4. Run: `cipherscan scan local --outdir /tmp/first-scan`

No toolchain, no compile step, nothing to configure.

## Path 2 - GitHub Actions builds it for you (recommended for development)

The repo ships `.github/workflows/build.yml`. Every push runs the
20-test suite, builds the release binary and packages the .deb on
GitHub's servers. From your phone:

1. Create a **private** GitHub repo named `cipherscan`.
2. Upload this source tree once (web browser: Add file > Upload
   files; your phone's Files app extracts the zip first). The
   one-time upload is the only awkward step; afterwards you edit
   single files in the GitHub mobile app or web editor.
3. Open the repo's **Actions** tab: watch tests pass, tap the run,
   download the `cipherscan-deb` artifact, install as in Path 1.

Free tier is sufficient (private repos include 2 000 CI minutes per
month; a full run costs about 2-3). The build is reproducible:
`packaging/build-deb.sh` is the same script CI runs, so a .deb built
on GitHub matches one built anywhere else, version for version.

## Path 3 - Phone as terminal, VPS as the machine

Install an SSH app (Termius, JuiceSSH). Rent any small Ubuntu VPS
(or use an existing server), then one-time setup:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
git clone <your-repo> && cd cipherscan
bash packaging/build-deb.sh
```

From then on the phone sends commands; the VPS compiles (~2-4 min).

## Path 4 - Termux (possible, not recommended)

Rust runs inside Termux on Android and this codebase compiles there
with patience. Keep it for experiments only: release builds and the
.deb must come from Path 1-3 so the shipped binary is built in a
controlled Linux environment (specification rule: reproducible,
signed builds).

## Division of labour

In the current arrangement the engineering agent builds and tests;
you decide, deploy and demonstrate. Paths 2 and 3 exist so the
pipeline never depends on one machine - or one person - being
available.
