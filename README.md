# EASY CASH — A MIPS Assembly Money Transaction Simulator

A text-based banking/transaction application written entirely in **MIPS Assembly**, designed to run in the [MARS](http://courses.missouristate.edu/kenvollmar/mars/) simulator. It combines secure login, balance tracking, and multiple bill-payment workflows into a single console-driven program.

## Problem

Many simple transaction demos only implement one or two operations (e.g., deposit/withdraw). Real-world usage typically requires juggling several kinds of payments — utility bills, ticket bookings, etc. — often across separate tools. EASY CASH consolidates these into one program so a user can manage all their transactions from a single menu.

## Features

- **Secure login** — username/password authentication with error feedback on invalid attempts.
- **Real-time balance tracking** — balance updates and prints immediately after every transaction.
- **Deposits & withdrawals** — with insufficient-funds protection (no negative balances).
- **Utility bill payments** — electricity, Sui gas, and internet bills, each with a yes/no confirmation step before the amount is deducted.
- **Ticket reservation** — choose from 5 ticket classes (Economy through Private Room), each with a fixed price, with a confirmation step before purchase.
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
5. Use the on-screen menu to check your balance, deposit/withdraw cash, pay bills, or book a ticket.

## Program Structure

| Routine | Responsibility |
|---|---|
| `login` / `string_equals` | Reads username & password, compares against stored credentials |
| `account_menu` | Displays the main menu and dispatches to the selected operation |
| `show_balance` | Prints the current balance |
| `deposit_cash` / `withdraw_cash` | Updates balance, guards against overdrawing |
| `pay_electricity` / `pay_gas` / `pay_internet` | Confirms, then deducts a user-entered bill amount |
| `deduct_balance` | Shared helper: subtracts an amount from balance, reports success/failure |
| `buy_ticket` | Validates ticket class, looks up its price, and charges the account |
| `exit_app` | Prints a farewell message and terminates the program |

## Notes on Design

The original bill-payment and ticket-purchase flows are implemented as small, independent routines that all funnel through one shared `deduct_balance` helper — this keeps the balance-update and insufficient-funds logic in a single place rather than duplicating it across every transaction type. String comparison for login is implemented from scratch (byte-by-byte, using a null-terminated reference string against a newline-terminated console input) since MIPS has no built-in string equality instruction.

## Possible Extensions

- Persistent storage (writing balance/account data to a file instead of resetting each run)
- Multiple user accounts instead of one hardcoded username/password
- Stronger authentication (PIN retries limit, lockout)
- A minimal GUI front-end instead of the console-only interface

## Contributors

Muhammad Sufiyan Aasim, Fahad Bin Nasir, Muhammad Taha
