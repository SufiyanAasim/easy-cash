# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).
For the narrative story behind each release (why, not just what), see
[docs/releases/](docs/releases/).

## [Unreleased]

### Changed

- Restructured the professional repo scaffolding: moved `*.asm` sources into `src/`, added `.github/` issue and PR templates, `docs/` (architecture, testing, troubleshooting), `tests/MANUAL_TEST_PLAN.md`, `scripts/verify_asm.py`, `examples/sample-session.md`, and the standard community files (`CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `SUPPORT.md`, `ROADMAP.md`, `RELEASE.md`, `LICENSE`).
- Split the single `easy_cash.asm` into four modules: `data.asm`, `main.asm`, `submenus.asm`, `helpers.asm`, linked via MARS's multi-file assembly and `.globl` exports.

## [1.0.3] - 2026-07-19 "Execute" — [release notes](docs/releases/v1.0.3-Execute.md)

### Added

- Nested menu architecture: Main Menu routes into Account Services, Bill Payments, and Settings submenus, each a real callable subroutine using `jal`/`jr $ra` with a stack-saved return address.
- Deposit bonus: automatic 1% credited on deposits of $10,000 or more.
- Maximum deposit limit ($100,000) alongside the existing withdrawal limit.
- Low-balance alert shown whenever balance drops below $500.
- Account Info view (holder name, dummy account number, balance).
- Clear Transaction History option.
- Confirm-before-exit prompt (Yes/No).
- Table of contents at the top of the source file.

### Changed

- Flat 11-item menu replaced by the Main Menu → submenu hierarchy above.

## [1.0.2] - 2026-07-19 "Decode" — [release notes](docs/releases/v1.0.2-Decode.md)

### Added

- Login lockout after 3 failed attempts.
- Change-password option (verifies current password, then overwrites it).
- Mobile balance top-up bill type.
- Per-transaction withdrawal limit ($50,000).
- Mini statement: logs and displays the last 10 transactions (type + amount).

### Changed

- Menu renumbered 1–11 to fit the new options.
- Contributor list reduced to a single author.

## [1.0.1] - 2026-07-19 "Fetch" — [release notes](docs/releases/v1.0.1-Fetch.md)

### Added

- Initial working MIPS Assembly rebuild of the original project-report source: login, balance check, deposit, withdraw, electricity/gas/internet bill payment, ticket reservation, exit.
- `string_equals` subroutine for byte-by-byte credential comparison (MIPS has no built-in string equality instruction).

### Fixed

- Undefined jump targets from the original report source (`account_balance`, `Buy`, `exit`, and others referenced but never defined).
- Duplicated balance-deduction logic across every bill type, consolidated behind one `deduct_balance` helper.

[Unreleased]: https://github.com/SufiyanAasim/easy-cash/compare/v1.0.3-Execute...HEAD
[1.0.3]: https://github.com/SufiyanAasim/easy-cash/releases/tag/v1.0.3-Execute
[1.0.2]: https://github.com/SufiyanAasim/easy-cash/releases/tag/v1.0.2-Decode
[1.0.1]: https://github.com/SufiyanAasim/easy-cash/releases/tag/v1.0.1-Fetch
