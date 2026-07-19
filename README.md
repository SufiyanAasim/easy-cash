<div align="center">

<img src="assets/logo.png" alt="EASY CASH Logo" width="140" />

# EASY CASH

**A MIPS Assembly money-transaction simulator with a nested menu system, spending limits, and transaction history — built to run entirely inside the MARS simulator**

[![Version](https://img.shields.io/badge/version-1.0.3%20Execute-8b5cf6?style=flat)](docs/releases/v1.0.3-Execute.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-22c55e?style=flat)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-MARS%20%28cross--platform%2C%20Java%29-64748b?style=flat)](http://courses.missouristate.edu/kenvollmar/mars/)
[![Static Checks](https://img.shields.io/badge/static%20checks-passing-16a34a?style=flat)](scripts/verify_asm.py)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-0ea5e9?style=flat)](CONTRIBUTING.md)

No installer, no accounts, no network — assemble four files in MARS and it runs.

[**Latest Release Notes**](docs/releases/v1.0.3-Execute.md) · [**Changelog**](CHANGELOG.md) · [**Roadmap**](ROADMAP.md) · [**Report a Bug**](.github/ISSUE_TEMPLATE/bug_report.md)

</div>

---

## ✨ Features

### 🔐 Secure Login
- Username/password authentication via a hand-written byte-by-byte `string_equals` comparison (MIPS has no built-in string equality instruction)
- **Attempt lockout** — 3 failed logins and the program exits for security

### 🧭 Nested Menu Navigation
- **Main Menu** routes into three submenus — Account Services, Bill Payments, Settings — each its own loop with a "Back to Main Menu" option
- Implemented with genuine MIPS call/return (`jal` / `jr $ra`) and a stack-saved return address, not another layer of `beq` chains

### 💰 Account Services
- **Check Balance**, with a low-balance alert whenever it drops below $500
- **Deposit** — capped at $100,000/transaction, with an automatic 1% bonus on deposits of $10,000 or more
- **Withdraw** — capped at $50,000/transaction, with insufficient-funds protection
- **Mini Statement** — the last 10 transactions (type + amount), with an option to clear the log

### 🧾 Bill Payments
- Electricity, Sui gas, internet, and mobile balance top-up — each with a yes/no confirmation before the amount is deducted

### 🎫 Ticket Reservation
- 5 fixed-price ticket classes (Economy through Private Room), confirmed before purchase

### ⚙️ Settings
- **Change Password** — re-verifies the current password before accepting a new one
- **View Account Info** — holder name, a dummy account number, current balance
- **Clear Transaction History**

### 🚪 Confirm-Before-Exit
- Exiting requires a yes/no confirmation instead of quitting on the first selection

---

## 🏗️ Architecture

```
┌───────────────────────────────────────────────────────────────┐
│                      src/main.asm                              │
│        Entry point · Login (+lockout) · Main Menu router       │
└───────┬─────────────────────┬──────────────────────┬──────────┘
        │ jal                 │ jal                  │ jal
        ▼                     ▼                      ▼
 src/submenus.asm      src/submenus.asm       src/helpers.asm
 account_services_menu  bill_payments_menu     ticket_reservation
 settings_menu                                 confirm_exit / exit_app
        │                     │                      │
        └──────────┬──────────┴──────────┬───────────┘
                    ▼                     ▼
          deduct_balance · record_history · print_balance · string_equals
                    │              (src/helpers.asm)
                    ▼
             src/data.asm  (all constants, buffers, message strings)
```

Every arrow that crosses a file is resolved at assemble time via
`.globl` — MARS has no `#include`; multi-file linking works by
assembling all four `src/*.asm` files together in one session (see
[Quick Start](#-quick-start)). Full breakdown, including why the
submenus need `$ra` stack discipline, in
[docs/architecture/README.md](docs/architecture/README.md).

---

## 🛠️ Technology Stack

| Layer | Technology |
|-------|-----------|
| Language | MIPS Assembly |
| Runtime | [MARS](http://courses.missouristate.edu/kenvollmar/mars/) (MIPS Assembler and Runtime Simulator) |
| I/O | MARS syscalls (print string/int, read string/int, exit) |
| Static verification | Python 3 (`scripts/verify_asm.py`) — optional, not needed to run the program |
| Architecture | 4-module split (`data` / `main` / `submenus` / `helpers`), linked via `.globl` |

### Dependencies

None. No external libraries, no bundled JARs, no package manager —
MARS itself is the only requirement.

---

## 📦 App Versions

| Version | Codename | Release Date | Highlights |
|---------|----------|--------------|------------|
| [v1.0.3](docs/releases/v1.0.3-Execute.md) | **Execute** | 2026-07-19 | Main Menu → submenu hierarchy with `jal`/`jr $ra` stack discipline, deposit bonus, deposit/withdrawal limits, low-balance alerts, account info, history clearing, confirm-exit |
| [v1.0.2](docs/releases/v1.0.2-Decode.md) | **Decode** | 2026-07-19 | Login lockout, password change, mobile top-up, withdrawal limit, transaction history + mini statement |
| [v1.0.1](docs/releases/v1.0.1-Fetch.md) | **Fetch** | 2026-07-19 | First working rebuild: login, balance, deposit/withdraw, bill payments, ticket reservation |

The current stable and supported release is **v1.0.3 Execute**. See the
full [Changelog](CHANGELOG.md) for the terse, version-by-version diff.

---

## 🚀 Quick Start

### Requirements
- Java Runtime Environment (to run `Mars.jar`)
- [MARS](http://courses.missouristate.edu/kenvollmar/mars/) itself

### Run it

1. Open all four files in `src/` as tabs in MARS: `data.asm`, `main.asm`, `submenus.asm`, `helpers.asm`.
2. **Settings menu → enable "Assemble all files in directory"** (one-time).
3. Assemble (`F3`) and run (`F5`) — MARS pulls in all four files and starts at `main` (in `src/main.asm`).
4. Log in with the demo credentials:
   - Username: `Taha`
   - Password: `2025`
5. From the Main Menu, drill into Account Services, Bill Payments, Ticket Reservation, or Settings.

See [examples/sample-session.md](examples/sample-session.md) for a full
console walkthrough, and [docs/troubleshooting/README.md](docs/troubleshooting/README.md)
if step 2 gets skipped and MARS reports undefined symbols.

---

## 🗺️ Menu Map

```
Main Menu
├── 1. Account Services
│   ├── 1. Check Balance
│   ├── 2. Deposit Cash        (bonus on deposits >= $10,000)
│   ├── 3. Withdraw Cash       (limit: $50,000/transaction)
│   ├── 4. Mini Statement
│   └── 5. Back to Main Menu
├── 2. Bill Payments
│   ├── 1. Electricity Bill
│   ├── 2. Sui Gas Bill
│   ├── 3. Internet Bill
│   ├── 4. Mobile Top-up
│   └── 5. Back to Main Menu
├── 3. Ticket Reservation
├── 4. Settings
│   ├── 1. Change Password
│   ├── 2. View Account Info
│   ├── 3. Clear Transaction History
│   └── 4. Back to Main Menu
└── 5. Exit Application (asks for confirmation)
```

---

## 🗂️ Project Structure

```
├── .github/                  Issue and pull request templates
├── docs/
│   ├── architecture/         Module map, control flow, register conventions
│   ├── releases/             Per-version release notes (v1.0.1-v1.0.3)
│   ├── testing/               How this project is verified (static + manual)
│   └── troubleshooting/      Common MARS multi-file assembly errors
├── examples/
│   └── sample-session.md     A full console walkthrough
├── scripts/
│   └── verify_asm.py         Static checks: labels, .globl exports, stack balance
├── src/
│   ├── data.asm               Constants, buffers, message strings
│   ├── main.asm               Entry point, login, Main Menu router
│   ├── submenus.asm          Account Services / Bill Payments / Settings
│   └── helpers.asm           Ticket Reservation + shared subroutines + exit
├── tests/
│   └── MANUAL_TEST_PLAN.md   Step-by-step scenarios to run in MARS
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── RELEASE.md
├── ROADMAP.md
├── SECURITY.md
└── SUPPORT.md
```

---

## 🧪 Testing

No automated unit-test framework exists for MIPS assembly running
inside MARS's GUI simulator, so this project uses two layers instead:

1. **Static checks** — `python scripts/verify_asm.py` confirms every label resolves, every cross-file reference is exported with `.globl`, and the stack push/pop counts balance.
2. **Manual functional testing** — [tests/MANUAL_TEST_PLAN.md](tests/MANUAL_TEST_PLAN.md) walks through all 29 scenarios across login, every submenu, ticket reservation, and exit.

Manual validation checklist (see the full plan for all 29):
1. Fail login 3 times and confirm the lockout message + exit.
2. Deposit $10,000+ and confirm the 1% bonus applies.
3. Withdraw over $50,000 and confirm the per-transaction limit blocks it.
4. Pay each of the four bill types and confirm they appear correctly labeled in the Mini Statement.
5. Purchase a ticket and confirm the balance drops by that class's listed price.
6. Change the password, then log out and back in with the new one.
7. Exit → confirm No, then confirm Yes, and check both paths behave correctly.

Details: [docs/testing/README.md](docs/testing/README.md).

---

## 🛡️ Security

Fully offline, single-user simulator — no network calls, no accounts,
no real financial integration, no persistent storage (balance and
history reset every run). See [SECURITY.md](SECURITY.md) for what that
means for reporting concerns.

---

## 🤝 Contributors

| Name | Role |
|------|------|
| Muhammad Sufiyan Aasim | Author — architecture, all four releases |

See [CONTRIBUTING.md](CONTRIBUTING.md) to get involved.

---

## 📄 License

[MIT License](LICENSE) © 2026 Muhammad Sufiyan Aasim.

---

<div align="center">

⭐ **Star this repo if you found the multi-file MIPS split useful.**

[Report Bug](.github/ISSUE_TEMPLATE/bug_report.md) · [Request Feature](.github/ISSUE_TEMPLATE/feature_request.md) · [Changelog](CHANGELOG.md)

</div>
