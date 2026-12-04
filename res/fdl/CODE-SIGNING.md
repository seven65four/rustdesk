# Code signing policy

FDL QuickSupport is maintained in the public RustDesk fork by FDL Solutions SRL. Application to SignPath Foundation and activation of its production signing policy are pending.

- Committers and reviewers are the authorized maintainers of the [FDL RustDesk fork](https://github.com/seven65four/rustdesk).
- Approvers are the repository owner and any maintainers explicitly designated in the SignPath project. Changes from outside the maintainer team and requests to sign a release require review.
- Maintainers must enable multifactor authentication for GitHub and SignPath. Build inputs, workflow changes and release commits require review before a signing request.
- See the [privacy notice](PRIVACY.md) for client network behavior and support-session data.

After acceptance, the attribution on signed release pages will be “Free code signing provided by SignPath.io, certificate by SignPath Foundation”. The production policy must require manual approval in SignPath. The Windows job verifies Authenticode, the timestamp and the publisher before it produces a SHA-256 for the signed binary.
