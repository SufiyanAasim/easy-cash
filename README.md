<div align="center">

<img src="assets/logo.png" alt="EASY CASH logo" width="130" />

# EASY CASH

**A modular MIPS Assembly money-transaction simulator with a nested menu hierarchy, spending limits, and transaction history**

[![MIPS Assembly](https://img.shields.io/badge/MIPS-Assembly-4EAA25?style=flat)](https://en.wikipedia.org/wiki/MIPS_architecture)
[![Python](https://img.shields.io/badge/Python-3.8%2B-3776AB?style=flat&logo=python&logoColor=white)](https://www.python.org/)
[![Version](https://img.shields.io/badge/version-1.0.3%20Execute-7c3aed?style=flat)](docs/releases/v1.0.3-Execute.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-22c55e?style=flat)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-MARS%20%28Java%29-64748b?style=flat)](http://courses.missouristate.edu/kenvollmar/mars/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-0ea5e9?style=flat)](CONTRIBUTING.md)

Monitor account balances, process bill payments, reserve tickets, and manage security settings inside the MARS simulator — split across four clean modules with no third-party dependencies.

[**Changelog**](CHANGELOG.md) · [**Roadmap**](ROADMAP.md) · [**Sample Session**](examples/sample-session.md) · [**Report a Bug**](.github/ISSUE_TEMPLATE/bug_report.md)

</div>

---

## 📸 Screenshots

Not yet checked in as graphical images — see [examples/sample-session.md](examples/sample-session.md) for the complete, exact console walkthrough showing real login prompts, submenu navigation, bill payments, and mini-statement outputs in text form.

---

## ✨ Features

### 🔐 Secure Authentication & Lockout
- Username and password verification via a custom byte-by-byte `string_equals` subroutine (since MIPS has no built-in string comparison instructions)
- **Account Lockout Protection** — automatically terminates the session after 3 consecutive failed login attempts

### 🧭 Nested Submenu Hierarchy
- **Main Menu** routes cleanly into **Account Services**, **Bill Payments**, **Ticket Reservation**, and **Settings**, each operating as its own distinct loop with a "Back to Main Menu" option
- Built using genuine MIPS subroutine call/return discipline (`jal` / `jr $ra`) with stack-preserved return addresses (`$ra`) to prevent branch chaining

### 💰 Account Services & Limits
- **Check Balance** — displays current balance with an automatic low-balance alert triggered whenever funds drop below $500
- **Deposit Cash** — enforced per-transaction cap ($100,000), plus an automatic **1% bonus credit** applied to deposits of $10,000 or more
- **Withdraw Cash** — enforced per-transaction cap ($50,000) with strict check against insufficient funds
- **Mini Statement** — logs and prints the last 10 transactions (transaction type and amount)

### 🧾 Bill Payments
- Dedicated options for **Electricity**, **Sui Gas**, **Internet**, and **Mobile Top-up**
- Includes interactive confirmation (`Are you sure? Yes/No`) before deducting payment amounts and recording the transaction

### 🎫 Ticket Reservation
- 5 tiered ticket classes (Economy to Private Room) with fixed pricing
- Interactive seat/ticket selection and balance verification prior to issuance

### ⚙️ Settings & Controls
- **Change Password** — prompts to re-verify current password before updating to a new password
- **View Account Info** — displays account holder name, assigned account number, and current balance
- **Clear Transaction History** — resets the transaction log on demand

### 🚪 Safe Exit
- Requires explicit confirmation (`Are you sure you want to exit? Yes/No`) to prevent accidental termination

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                      src/main.asm                       │
│      Entry point · Login (+lockout) · Main Menu router  │
└────────────────┬──────────────────┬─────────────────────┘
                 │ jal              │ jal
     ┌───────────▼───────────┐  ┌───▼─────────────────────┐
     │   src/submenus.asm    │  │     src/helpers.asm     │
     │ account_services_menu │  │   ticket_reservation    │
     │  bill_payments_menu   │  │   shared subroutines    │
     │     settings_menu     │  │   confirm_exit/exit_app │
     └───────────┬───────────┘  └───┬─────────────────────┘
                 │                  │
                 └────────┬─────────┘
                          ▼
        deduct_balance · record_history · print_balance
                          │
                          ▼
                    src/data.asm
        (constants, buffers, static message strings)
```

Every cross-file reference is exported with `.globl` declarations and resolved at assemble time when MARS loads all four `src/*.asm` modules together in a single session. Full architecture details are available in [docs/architecture/README.md](docs/architecture/README.md).

---

## 🛠️ Technology Stack

| Tool | Purpose |
|------|---------|
| `MIPS Assembly` | Core application logic, menu routing, string comparisons, and stack operations |
| `MARS Simulator` | MIPS Assembler and Runtime Simulator providing syscall I/O (`print_string`, `read_int`, etc.) |
| `python3` (`verify_asm.py`) | Static verification suite checking label uniqueness, `.globl` exports, and push/pop balance |

No external libraries, language runtimes, or package managers are required — MARS (`Mars.jar`) is the sole requirement to assemble and run the application.

---

## 🚀 Getting Started

### Requirements
- Java Runtime Environment (JRE 8+ to execute `Mars.jar`)
- [MARS Simulator](http://courses.missouristate.edu/kenvollmar/mars/)
- Python 3 (optional, required only to run the static verification check `scripts/verify_asm.py`)

### Install and verify

```bash
git clone https://github.com/SufiyanAasim/easy-cash.git
cd easy-cash
python scripts/verify_asm.py src/
```

### Launch in MARS

1. Open all four files inside `src/` as separate tabs inside MARS: `data.asm`, `main.asm`, `submenus.asm`, `helpers.asm`.
2. Go to top menu: **Settings → check "Assemble all files in directory"** (this is mandatory so MARS links cross-file `.globl` symbols).
3. Press `F3` to Assemble and `F5` to Run. The application starts at `main` inside `src/main.asm`.
4. Log in using the default demo credentials:
   - **Username:** `Taha`
   - **Password:** `2025`

See [examples/sample-session.md](examples/sample-session.md) for a full console walkthrough and [docs/troubleshooting/README.md](docs/troubleshooting/README.md) if you encounter any assembly errors.

---

## ⚙️ Configuration

Application constants, transaction limits, and default credentials are defined centrally in `src/data.asm`:

| Constant / Buffer | Default Value | Description |
|-------------------|---------------|-------------|
| `saved_username` | `"Taha"` | Default login username |
| `saved_password` | `"2025"` | Default login password |
| `MAX_DEPOSIT` | `$100,000` | Maximum allowable deposit per transaction |
| `MAX_WITHDRAW` | `$50,000` | Maximum allowable withdrawal per transaction |
| `LOW_BALANCE_WARN` | `$500` | Balance threshold that triggers the low-balance alert |
| `BONUS_THRESHOLD` | `$10,000` | Deposit amount required to trigger the 1% bonus credit |

---

## 📦 Packaging & Distribution

While MIPS Assembly code does not compile to a standalone `.exe` or `.deb` package, the modular architecture packages cleanly for distribution across academic and evaluation environments:

```bash
# Verify static structure across all modules before sharing
python scripts/verify_asm.py src/
```

All four files (`data.asm`, `main.asm`, `submenus.asm`, `helpers.asm`) must be kept together in `src/` when distributed so that MARS can assemble them into a cohesive memory model.

---

## 📜 Release History

We follow [Keep a Changelog](CHANGELOG.md) and [Semantic Versioning](https://semver.org/). Each release includes detailed narrative write-ups under `docs/releases/`:

| Version | Codename | Release Date | Status | Key Highlights | Release Notes |
|---------|----------|--------------|--------|----------------|---------------|
| `v1.0.3` | **Execute** | 2026-07-19 | Stable | Nested Main Menu → submenu hierarchy with `jal`/`jr $ra` stack discipline, deposit bonus, spending limits, low-balance alerts, account info, history clearing, confirm-exit | [v1.0.3-Execute.md](docs/releases/v1.0.3-Execute.md) |
| `v1.0.2` | **Decode** | 2026-07-19 | Stable | Login lockout after 3 failed attempts, change-password option, mobile balance top-up bill type, withdrawal limit, mini statement (last 10 transactions) | [v1.0.2-Decode.md](docs/releases/v1.0.2-Decode.md) |
| `v1.0.1` | **Fetch** | 2026-07-19 | Pre-release | Initial working MIPS Assembly rebuild: login, balance check, deposit/withdraw, electricity/gas/internet bill payments, ticket reservation, and `string_equals` helper | [v1.0.1-Fetch.md](docs/releases/v1.0.1-Fetch.md) |

---

## 🐳 Docker & ☁️ Cloud Deployment

Not applicable. This is a local, offline MIPS Assembly application designed specifically to execute within the MARS MIPS Assembler and Runtime Simulator. It does not run network services, bind to ports, or interact with host containers.

---

## 🗂️ Project Structure

```
easy-cash/
├── assets/
│   └── logo.png               # Project header artwork
├── docs/
│   ├── architecture/          # Module map, control flow, register conventions
│   ├── releases/              # Narrative release notes (v1.0.1 through v1.0.3)
│   ├── testing/               # Verification documentation
│   └── troubleshooting/       # Common MARS multi-file assembly errors
├── examples/
│   └── sample-session.md      # Full interactive console walkthrough
├── scripts/
│   └── verify_asm.py          # Static checks: unique labels, .globl exports, stack balance
├── src/
│   ├── data.asm               # Constants, buffers, static message strings
│   ├── main.asm               # Entry point, login logic, Main Menu router
│   ├── submenus.asm           # Account Services, Bill Payments, and Settings submenus
│   └── helpers.asm            # Ticket reservation, shared helpers, and exit procedures
├── tests/
│   └── MANUAL_TEST_PLAN.md    # 29 functional scenarios to execute inside MARS
├── .editorconfig
├── .gitattributes
├── .gitignore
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

```bash
python scripts/verify_asm.py src/
```

Because MIPS assembly running inside the graphical MARS simulator does not have a standard automated unit-testing harness, testing is performed in two layers:
1. **Static Verification Suite (`verify_asm.py`)** — automatically verifies that all jump/branch targets exist, no duplicate labels are declared across modules, cross-file references match `.globl` declarations, and stack `push` (`addi $sp, $sp, -4`) / `pop` (`addi $sp, $sp, 4`) instructions are balanced.
2. **Manual Test Plan (`MANUAL_TEST_PLAN.md`)** — provides 29 comprehensive functional scenarios covering authentication lockout, submenu routing, bill payment deductions, mini statement logging, and password updates inside MARS.

---

## ⚡ Performance

Execution speed inside MARS is instantaneous for UI routing, menu rendering, and memory updates. The static verification script (`verify_asm.py`) completes in under 50 milliseconds on the full `src/` codebase.

---

## 🌐 API Documentation

Not applicable — this project is a self-contained MIPS Assembly simulation with no network APIs or external endpoints.

---

## ⌨️ Menu Navigation Shortcuts

| Key | Menu / Action |
|-----|---------------|
| `1` | Open Account Services (Balance, Deposit, Withdraw, Mini Statement) |
| `2` | Open Bill Payments (Electricity, Sui Gas, Internet, Mobile Top-up) |
| `3` | Open Ticket Reservation (5 class tiers) |
| `4` | Open Settings (Change Password, View Info, Clear History) |
| `5` | Exit Application (triggers confirmation dialog) |

---

## 🛡️ Security

This application is a local, offline simulation. For runtime security within the simulated session, it enforces account lockout after 3 consecutive failed login attempts (`src/main.asm`) and re-authenticates current passwords before applying password updates (`src/submenus.asm`). See [SECURITY.md](SECURITY.md) for full policy details.

---

## 🧩 Contributing

Bug reports, feature suggestions, and pull requests are welcome. Please review [CONTRIBUTING.md](CONTRIBUTING.md) and use our templates inside `.github/ISSUE_TEMPLATE/` to get started.

---

## 🗺️ Roadmap

See [ROADMAP.md](ROADMAP.md) for current capabilities, known limitations, and planned future improvements.

---

## ❓ FAQ

**Why is the code split into four `.asm` files instead of one?**  
A single 800+ line assembly file quickly becomes difficult to read and maintain. Splitting into `data.asm`, `main.asm`, `submenus.asm`, and `helpers.asm` isolates concerns and mirrors modern software architecture.

**How does MARS link symbols across multiple `.asm` files?**  
By enabling **Settings → Assemble all files in directory**, MARS loads all `.asm` files in `src/` into a single global symbol table. Exported symbols marked with `.globl` are resolved automatically across file boundaries.

**Can I run this without the MARS simulator?**  
The codebase relies on MARS-specific syscalls (such as `syscall 4` for string printing and `syscall 5` for integer reading). Running on physical MIPS hardware or other simulators (like SPIM) requires mapping those syscall numbers accordingly.

**Where is transaction history stored?**  
Transaction logs and balances reside in simulated RAM buffers (`src/data.asm`). Because MARS simulates memory dynamically, all history resets clean each time the simulator is restarted.

---

## 🩺 Troubleshooting

See [docs/troubleshooting/README.md](docs/troubleshooting/README.md) for solutions to common MARS issues, including:
- `Symbol not found` errors caused by forgetting to enable *Assemble all files in directory*.
- Stack imbalances during nested subroutine execution.
- Input buffer issues when reading strings via `syscall 8`.

---

## 🙏 Acknowledgements

Built using standard MIPS architecture conventions and tested inside Missouri State University's [MARS MIPS Assembler and Runtime Simulator](http://courses.missouristate.edu/kenvollmar/mars/).

---

## 💬 Support

If you have questions, need assistance with assembly linking, or want to report issues, please check our [SUPPORT.md](SUPPORT.md) guide.

---

## 🤝 Contributors

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/SufiyanAasim">
        <img src="https://github.com/SufiyanAasim.png" width="72" alt="SufiyanAasim"/><br/>
        <sub><b>Muhammad Sufiyan Aasim</b></sub>
      </a><br/>
      <sub>Author &amp; Maintainer</sub><br/>
      <sub>MIPS Assembly · Modular Architecture · Verification · Docs</sub>
    </td>
  </tr>
</table>

| Area | Owner |
|------|-------|
| `src/main.asm` — Entry point, login, lockout, and Main Menu router | [@SufiyanAasim](https://github.com/SufiyanAasim) |
| `src/submenus.asm` — Account Services, Bill Payments, and Settings submenus | [@SufiyanAasim](https://github.com/SufiyanAasim) |
| `src/helpers.asm` — Ticket reservation, shared subroutines, and exit procedures | [@SufiyanAasim](https://github.com/SufiyanAasim) |
| `src/data.asm` — Constants, memory buffers, and static message strings | [@SufiyanAasim](https://github.com/SufiyanAasim) |
| `scripts/verify_asm.py` — Static verification checks and structural analysis | [@SufiyanAasim](https://github.com/SufiyanAasim) |
| `docs/`, `.github/` — Architecture documentation, release notes, and community templates | [@SufiyanAasim](https://github.com/SufiyanAasim) |

---

## 📄 License

[MIT License](LICENSE) © 2026 Muhammad Sufiyan Aasim (@SufiyanAasim).

---

<div align="center">

[Report Bug](.github/ISSUE_TEMPLATE/bug_report.md) · [Request Feature](.github/ISSUE_TEMPLATE/feature_request.md) · [Ask a Question](.github/ISSUE_TEMPLATE/question.md)

</div>
