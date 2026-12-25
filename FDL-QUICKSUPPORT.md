# FDL QuickSupport — project documentation

## What this project is

**FDL QuickSupport** is the remote-support client that **FDL Solutions SRL**
(República Dominicana) gives its customers so an FDL technician can connect to
their computer with the customer's consent. It is a branded, preconfigured
build of [RustDesk](https://github.com/rustdesk/rustdesk), produced entirely
from this public fork.

- Upstream project: `rustdesk/rustdesk` — this repository is its public fork.
- License: **GNU Affero General Public License v3.0 (AGPL-3.0)**, same as
  upstream. There is no proprietary code in what is built or published from
  this repository; the FDL configuration (branding and server addresses)
  travels as data, not as closed code.
- FDL changes live on the branch **`codex/fdl-quicksupport-windows`**, which
  derives from an upstream branch, so every FDL delta over upstream is
  reviewable in the open.

## What the FDL build changes over upstream

1. Branding (name, icon, publisher strings) for FDL Solutions.
2. Preconfigured rendezvous/relay: the client ships pointing at FDL's own
   self-hosted RustDesk server infrastructure (`relay.fdlsolutions.com.do`),
   so support sessions never depend on third-party relays.
3. A Windows-only QuickSupport packaging (x64 and ARM64 builds, plus an x86
   packaging step) produced by the dedicated workflow
   `.github/workflows/fdl-quicksupport-windows.yml`.

The generator used to assemble custom clients in this project family,
**RDGen** (`seven65four/rdgen`), is GPL-3.0 software based on
`bryangerlach/rdgen`. The signed artifacts, however, are the client binaries
built from **this** repository.

## How it is built — and why you can verify it

Every published binary is built **automatically by GitHub Actions from this
repository**; no manually built binaries are published.

- QuickSupport variant: `.github/workflows/fdl-quicksupport-windows.yml`
  (runs on every push to `codex/fdl-quicksupport-windows`, on
  `fdl-quicksupport-windows-sign-v*` tags, and on manual dispatch).
- Versioned releases: `.github/workflows/flutter-tag.yml` builds the tagged
  tree and publishes the GitHub Release with its binaries.

Because the build is a public Actions run over a public tree, anyone can
trace each released binary back to the exact source that produced it — which
is also what SignPath.io verifies per release once code signing is active.

## Releases and versioning

Versions follow the upstream RustDesk version plus an FDL revision suffix:
for example, **`1.5.3-1`** is the first FDL release built from the RustDesk
1.5.3 tree. Each release is a GitHub Release on this repository containing:

- the Windows binaries produced by the Actions run for that tag,
- release notes describing the FDL deltas,
- the complete corresponding source, which is the tagged tree itself
  (this also satisfies the AGPL §6 source offer for the binaries we
  distribute: the source of every distributed binary is this repository at
  the release tag).

## Verifying a download

- **Integrity:** compare the SHA-256 of your download with the checksums
  published in the release notes.
- **Publisher / code signing:** see the code signing policy below. Until
  SignPath Foundation approval is active, the x64/ARM64 binaries carry no
  public-CA signature — verify them by checksum and by downloading only from
  this repository's Releases page or from FDL's own download portal, which
  links back here.

## Code signing policy

The full policy, in Spanish, is published by FDL Solutions at
**https://fdlsolutions.com.do/firma-de-codigo**. Summary:

- **Scope.** The Windows **x64 and ARM64** executables built by FDL from
  this repository are signed through **SignPath Foundation**. The **x86**
  executable is the official upstream RustDesk binary and keeps its upstream
  publisher signature (PURSLANE); FDL does not re-sign it. No drivers, no
  macOS builds, no third-party binaries.
- **What gets signed.** Only artifacts built by GitHub Actions from tagged
  releases of this public repository are submitted for signing. **No
  locally built binary is ever signed.**
- **Roles.** Author/committer and reviewer: **FDL Solutions SRL**
  (GitHub: `seven65four`). Approver: a single person — the owner of FDL
  Solutions SRL — who reviews the version and SHA-256 and approves every
  signing request manually, with MFA enabled on GitHub and SignPath.
- **Attribution.** Free code signing provided by SignPath.io, certificate by
  SignPath Foundation.
- **Privacy.** FDL QuickSupport connects only to FDL's own rendezvous/relay
  servers when the user starts a support session. Privacy policy:
  https://fdlsolutions.com.do/privacidad.

## Maintainer

Maintained by **FDL Solutions SRL** as part of its customer support service.
The project is used in production: FDL technicians support customers daily
with clients built from this repository against FDL's self-hosted relay
infrastructure (in service since December 2026).
