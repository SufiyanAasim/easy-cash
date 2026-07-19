# Manual Test Plan

Run these in MARS after assembling all four files in `src/` (see
[docs/testing/README.md](../docs/testing/README.md)). Each scenario
lists the inputs to type and the expected outcome.

## Login

| # | Steps | Expected |
|---|---|---|
| 1 | Username `Taha`, password `2025` | Logs in, shows Main Menu |
| 2 | Username `wrong`, password `2025` | "Invalid credentials", re-prompts |
| 3 | Fail login 3 times in a row | "Too many failed login attempts. Exiting for security." then the program terminates |

## Account Services

| # | Steps | Expected |
|---|---|---|
| 4 | Check Balance (fresh run) | Balance is `0` |
| 5 | Deposit `500` | Balance becomes `500`, no bonus message |
| 6 | Deposit `10000` | Balance increases by `10000` **plus** a `100` bonus (1%), with a "Deposit bonus..." message |
| 7 | Deposit `200000` | "Deposit exceeds the maximum allowed per transaction ($100000)", balance unchanged |
| 8 | Withdraw more than current balance | "Insufficient balance for this transaction.", balance unchanged |
| 9 | Withdraw `60000` (over the limit) | "Amount exceeds the per-transaction withdrawal limit ($50000)." |
| 10 | Withdraw an amount that drops balance below `500` | Balance updates, then a low-balance notice prints |
| 11 | Mini Statement after a few transactions | Lists each transaction with its type label and amount |
| 12 | Mini Statement with zero transactions | "No transactions recorded yet." |
| 13 | Back to Main Menu | Returns to Main Menu (not stuck in submenu) |

## Bill Payments

| # | Steps | Expected |
|---|---|---|
| 14 | Electricity Bill → confirm Yes → valid amount within balance | "Bill paid successfully!", balance decreases, appears in Mini Statement as "Electricity Bill" |
| 15 | Any bill → confirm No | "Payment cancelled.", balance unchanged |
| 16 | Any bill → amount greater than balance | "Insufficient balance for this transaction." |
| 17 | Repeat 14 for Sui Gas, Internet, and Mobile Top-up | Same pattern, correct label in Mini Statement |

## Ticket Reservation

| # | Steps | Expected |
|---|---|---|
| 18 | Select class `1`-`5`, confirm Yes, sufficient balance | "Ticket purchased successfully!", balance decreases by that class's listed price |
| 19 | Select class `0` or `6` | "Invalid ticket class selected." |
| 20 | Confirm No | "Payment cancelled." |
| 21 | Insufficient balance | "Insufficient balance for this transaction." |

## Settings

| # | Steps | Expected |
|---|---|---|
| 22 | Change Password: correct current password, new password `abcd` | "Password updated successfully." |
| 23 | Log out (re-run) and log in with the new password | Succeeds |
| 24 | Change Password: wrong current password | "Current password incorrect. Password not changed." |
| 25 | View Account Info | Shows username, dummy account number, and current balance |
| 26 | Clear Transaction History, then View Mini Statement | "Transaction history cleared." then "No transactions recorded yet." |

## Exit

| # | Steps | Expected |
|---|---|---|
| 27 | Exit Application → confirm No | "Exit cancelled. Returning to main menu.", back at Main Menu |
| 28 | Exit Application → confirm Yes | Farewell message, program terminates |

## Invalid input

| # | Steps | Expected |
|---|---|---|
| 29 | Enter an out-of-range number at any menu/submenu | "Invalid option. Please choose a number from the menu.", re-prompts without crashing |
