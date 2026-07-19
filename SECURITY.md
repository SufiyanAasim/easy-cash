# Security Policy

## Scope

EASY CASH is an educational MIPS Assembly program that runs entirely
inside the [MARS](http://courses.missouristate.edu/kenvollmar/mars/)
simulator on your own machine. It has no network access, no real
financial integration, and no persistent storage — "balance" and
"transaction history" exist only in simulated memory for the duration
of one run. There is no production deployment and no real user data
involved.

That said, the project still aims to model reasonable practices within
that scope (e.g. it doesn't hardcode a password anywhere except the
single intentionally-documented demo credential, and login attempts are
rate-limited via a lockout counter as a design example).

## Reporting a concern

If you find something that looks like a real security issue (as opposed
to a functional bug — please use a regular
[bug report](.github/ISSUE_TEMPLATE/bug_report.md) for those), please
**do not open a public issue**. Instead, contact the maintainer directly
so it can be reviewed before any public disclosure.

## Supported versions

| Version | Supported |
|---|---|
| `v1.0.3-Execute` and later | ✅ |
| Earlier pre-releases | ❌ (superseded, kept only as git tags for history) |
