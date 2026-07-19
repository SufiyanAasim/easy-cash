# EASY CASH — A MIPS Assembly Money Transaction Simulator

A text-based banking/transaction application written entirely in **MIPS Assembly**, designed to run in the [MARS](http://courses.missouristate.edu/kenvollmar/mars/) simulator. It combines secure login, a nested menu system, balance tracking, multiple bill-payment workflows, and transaction history into a single console-driven program.

## Problem

Many simple transaction demos only implement one or two operations (e.g., deposit/withdraw) as a single flat list of options. Real-world usage typically requires grouping several kinds of operations — account actions, bill payments, settings — with no record of what was done. EASY CASH consolidates these into one program with a proper menu hierarchy and a transaction history.

## Features

- **Secure login with lockout** — username/password authentication; after 3 failed attempts, the program exits for security.
- **Nested menu navigation** — a Main Menu routes into three submenus (Account Services, Bill Payments, Settings), each its own loop with a "Back to Main Menu" option, implemented with proper MIPS call/return (`jal` / `jr $ra`) and stack-saved return addresses rather than one long flat list.
- **Change password** — update the account password after re-confirming the current one.
- **Real-time balance tracking with low-balance alerts** — balance prints after every transaction, with a warning if it drops below $500.
- **Deposits** — with a maximum per-transaction limit ($100,000) and an automatic 1% bonus on deposits of $10,000 or more.
- **Withdrawals** — with insufficient-funds protection and a per-transaction withdrawal limit ($50,000).
- **Utility bill payments** — electricity, Sui gas, internet, and mobile balance top-up, each with a yes/no confirmation step before the amount is deducted.
- **Ticket reservation** — choose from 5 ticket classes (Economy through Private Room), each with a fixed price, with a confirmation step before purchase.
- **Account info view** — shows the account holder's name, a dummy account number, and current balance.
- **Mini statement** — view up to the last 10 transactions (type + amount) recorded during the session, with an option to clear the history.
- **Confirm-before-exit** — exiting the application requires a yes/no confirmation instead of quitting immediately.
- **Input validation** — invalid menu choices and invalid ticket classes are caught and reported instead of crashing or silently failing.

## Technologies

- **MIPS Assembly Language** — the entire program logic, control flow, and string handling is hand-written in MIPS.
- **MARS (MIPS Assembler and Runtime Simulator)** — used to assemble, run, and debug the program interactively via console I/O.

## Running the Project

1. Download and open [MARS](http://courses.missouristate.edu/kenvollmar/mars/) (`Mars.jar`).
2. Open [`easy_cash.asm`](easy_cash.asm) in MARS.
3. Assemble (`F3`) and run (`F5`).
4. Log in with the demo credentials:
   - Username: `Taha`
   - Password: `2025`
5. From the Main Menu, drill into Account Services, Bill Payments, Ticket Reservation, or Settings.

## Menu Map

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

## Program Structure

A table of contents at the top of [`easy_cash.asm`](easy_cash.asm) lists every section in file order. Broad strokes:

| Routine | Responsibility |
|---|---|
| `login` / `string_equals` | Reads username & password, compares against stored credentials, tracks failed attempts |
| `main_menu` | Top-level loop; dispatches into the three submenus and the exit confirmation via `jal` |
| `account_services_menu` | Balance / deposit / withdraw / mini statement, looped until "Back" |
| `bill_payments_menu` | Electricity / gas / internet / mobile top-up, looped until "Back" |
| `ticket_reservation` | Validates ticket class, looks up its price, and charges the account |
| `settings_menu` | Change password / view account info / clear history, looped until "Back" |
| `deduct_balance` | Shared helper: subtracts an amount from balance, reports success/failure |
| `record_history` / print via `mini statement` blocks | Logs each successful transaction and displays it on demand |
| `print_balance` | Shared helper: prints balance and raises a low-balance notice if needed |
| `confirm_exit` / `exit_app` | Confirms intent to quit, then prints a farewell message and terminates |

## Notes on Design

The three submenus (`account_services_menu`, `bill_payments_menu`, `settings_menu`) and `ticket_reservation` are true callable subroutines: each pushes `$ra` onto the stack on entry and pops it right before returning with `jr $ra`, so `main_menu` can `jal` into them and resume its own loop correctly afterward — this is what lets deeply nested calls (e.g. a bill-payment action calling `deduct_balance`, which itself returns before the submenu loop continues) work without losing track of where to return. Bill-payment and ticket-purchase flows still funnel through one shared `deduct_balance` helper so the balance-update and insufficient-funds logic lives in one place. String comparison (used for both login and password change) is implemented from scratch, byte-by-byte, since MIPS has no built-in string equality instruction.

## Possible Extensions

- Persistent storage (writing balance/account data to a file instead of resetting each run)
- Multiple user accounts instead of one hardcoded username
- A minimal GUI front-end instead of the console-only interface
- Circular/overwriting history buffer instead of capping at 10 entries

## Author

Muhammad Sufiyan Aasim
