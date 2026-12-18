# Security Policy

This policy covers the "VApp - Vodič kroz Valjevo" Android and iOS app and the code in
this repository.

## Supported versions

Security fixes are released only for the latest published version of the app.
Please update to the newest version from the store before reporting.

| Version | Supported |
| --- | --- |
| Latest release (2.1.x) | Yes |
| Older releases | No |

## Reporting a vulnerability

**Please do not open a public issue, pull request, or in-app bug report for a
security problem.** In-app bug reports are not a private channel.

Report privately through one of these:

1. **GitHub private vulnerability reporting** (preferred): open the
   [Security tab](https://github.com/andjelkadzida/vodic_kroz_valjevo/security/advisories/new)
   and choose "Report a vulnerability".
2. **Email**: [andjelkadzida@gmail.com](mailto:andjelkadzida@gmail.com) with
   the subject "Security: vodic_kroz_valjevo".

Please include:

- what the issue is and what an attacker could do with it
- steps to reproduce, or a proof of concept
- the app version, platform (Android or iOS), OS version and device model
- whether the issue is already known to anyone else

Reports are welcome in English or Serbian.

## What to expect

This project is maintained by one person in their spare time, so these are
targets rather than guarantees:

- acknowledgement within 7 days
- an initial assessment within 14 days
- a fix or mitigation in the next release for confirmed issues, with credit to
  the reporter in the release notes unless you prefer to stay anonymous

Please allow up to 90 days before public disclosure, and coordinate the timing
with the maintainer.

## Scope

In scope:

- the application code in this repository (Dart, Android and iOS host code)
- the app's handling of user data, including bug reports sent to Back4App
- misconfiguration of the app's Back4App backend, such as guide classes that
  accept public writes, or data that should not be publicly readable
- a master key or other secret found in a published build or in this
  repository's history
- the GitHub Actions workflows in this repository

Out of scope:

- the Back4App application ID and client key bundled in the app. These are
  public client settings by design and can be extracted from any APK or IPA;
  access is controlled by class-level permissions on the backend.
- vulnerabilities in Back4App, Parse Server, Flutter, or third-party packages
  themselves. Report those to their maintainers; do tell us if the app needs
  to update a dependency because of one.
- issues that require a rooted or jailbroken device, or physical access to an
  unlocked device
- denial of service, spam, or automated flooding of the backend
- social engineering of the maintainer or of Back4App staff

## Testing guidelines

- Do not modify or delete guide content, and do not access, change, or retain
  other people's data. Stop and report as soon as you can show the issue.
- Do not run tests that degrade the service for other users.
- Research carried out in good faith under this policy will not be pursued
  legally by the maintainer.

## How the project handles security

- Dependencies and GitHub Actions are kept current with Dependabot.
- Workflows and Android host code are scanned with CodeQL; Dart code is checked
  with `dart analyze`.
- No secrets are stored in the repository or in the app bundle. The Back4App
  master key is kept outside the app and is rotated if it is ever exposed.