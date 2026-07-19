# EASY CASH — A MIPS Assembly Money Transaction Simulator

A text-based banking/transaction application written entirely in **MIPS Assembly**, designed to run in the [MARS](http://courses.missouristate.edu/kenvollmar/mars/) simulator. It combines secure login, balance tracking, multiple bill-payment workflows, and transaction history into a single console-driven program.

## Problem

Many simple transaction demos only implement one or two operations (e.g., deposit/withdraw). Real-world usage typically requires juggling several kinds of payments — utility bills, ticket bookings, etc. — often across separate tools, with no record of what was done. EASY CASH consolidates these into one program so a user can manage all their transactions, with a history, from a single menu.

## Features

- **Secure login with lockout** — username/password authentication; after 3 failed attempts, the program exits for security.
- **Change password** — update the account password after re-confirming the current one.
- **Real-time balance tracking** — balance updates and prints immediately after every transaction.
- **Deposits & withdrawals** — with insufficient-funds protection and a per-transaction withdrawal limit ($50,000).
- **Utility bill payments** — electricity, Sui gas, internet, and mobile balance top-up, each with a yes/no confirmation step before the amount is deducted.
- **Ticket reservation** — choose from 5 ticket classes (Economy through Private Room), each with a fixed price, with a confirmation step before purchase.
- **Mini statement** — view up to the last 10 transactions (type + amount) recorded during the session.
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
5. Use the on-screen menu to check your balance, deposit/withdraw cash, pay bills, book a ticket, change your password, or view your mini statement.

## Program Structure

| Routine | Responsibility |
|---|---|
| `login` / `string_equals` | Reads username & password, compares against stored credentials, tracks failed attempts |
| `change_password` | Verifies the current password, then overwrites it with a new one |
| `account_menu` | Displays the main menu and dispatches to the selected operation |
| `show_balance` | Prints the current balance |
| `deposit_cash` / `withdraw_cash` | Updates balance, guards against overdrawing and against exceeding the withdrawal limit |
| `pay_electricity` / `pay_gas` / `pay_internet` / `pay_mobile` | Confirms, then deducts a user-entered bill amount |
| `deduct_balance` | Shared helper: subtracts an amount from balance, reports success/failure |
| `buy_ticket` | Validates ticket class, looks up its price, and charges the account |
| `record_history` / `mini_statement` | Logs each successful transaction and prints a mini statement on demand |
| `exit_app` | Prints a farewell message and terminates the program |

## Notes on Design

Bill-payment and ticket-purchase flows are implemented as small, independent routines that all funnel through one shared `deduct_balance` helper — this keeps the balance-update and insufficient-funds logic in a single place rather than duplicating it across every transaction type. String comparison (used for both login and password change) is implemented from scratch, byte-by-byte, since MIPS has no built-in string equality instruction. Transaction history is stored as two parallel word arrays (type codes and amounts) capped at 10 entries, with an address table (`type_labels`) used to look up the display string for each type code without a long chain of branches.

## Possible Extensions

- Persistent storage (writing balance/account data to a file instead of resetting each run)
- Multiple user accounts instead of one hardcoded username
- A minimal GUI front-end instead of the console-only interface
- Circular/overwriting history buffer instead of capping at 10 entries

## Author

Muhammad Sufiyan Aasim
