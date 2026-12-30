# Security Policy

## Supported versions

The latest release of the grammar contract receives security fixes.
Older releases are not maintained — upgrade to the latest version.

| Version | Supported |
|---|---|
| 0.x (latest) | yes |
| older than latest | no |

## Reporting a vulnerability

Please report security vulnerabilities privately through GitHub's
private vulnerability reporting:

<https://github.com/asciichem/asciichem-grammar/security/advisories/new>

Do not open a public issue, pull request, or discussion for a suspected
vulnerability.

Please include:

- a description of the vulnerability and its impact
- steps to reproduce, or a proof of concept
- the affected version(s) and environment
- any suggested remediation

We will acknowledge the report in the GitHub advisory thread, investigate
it, and coordinate a fix and disclosure with you. Please allow time for a
fix to be released before public disclosure.

## Scope

In scope:

- the PARG grammar contract and the checksummed portable artifact
  published from it, together with their recorded checksums
- the corpus-parity harness and the other scripts in this repository
- the GitHub Actions workflows in this repository

Out of scope:

- the parser engines and implementations that register the artifact
  (asciichem-ruby, asciichem-ts, asciichem-py, asciichem-rs, parsanol)
  — report those to their own projects
- vulnerabilities in the transitive dependencies of the compiler
  tooling — report those to the upstream package maintainers (our
  scheduled dependency scan surfaces them here as well)
- reports that a vendored copy of the artifact was tampered with
  downstream — verify vendored copies against the recorded checksums
  and report the tampering to the project that vendored them
