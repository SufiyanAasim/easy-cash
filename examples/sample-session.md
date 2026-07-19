# Sample Session

A walkthrough of a typical run, showing what the MARS console prints at
each step. Useful as a reference if you want to check your own run
looks right without re-reading the source.

```
===================== ACCOUNT LOGIN =====================

Enter username: Taha
Enter password: 2025

===================================================
            WELCOME TO EASY CASH
===================================================

 1. Account Services
 2. Bill Payments
 3. Ticket Reservation
 4. Settings
 5. Exit Application

Select an option: 1

--- ACCOUNT SERVICES ---
 1. Check Balance
 2. Deposit Cash
 3. Withdraw Cash
 4. Mini Statement
 5. Back to Main Menu

Select an option: 2

Enter amount to deposit: $12000

Deposit bonus of $120 applied for a large deposit!

Your current balance is: $12120

--- ACCOUNT SERVICES ---
...
Select an option: 3

Enter amount to withdraw: $60000

Amount exceeds the per-transaction withdrawal limit ($50000).

--- ACCOUNT SERVICES ---
...
Select an option: 4

----------------- MINI STATEMENT -----------------
Deposit           $12000
---------------------------------------------------

--- ACCOUNT SERVICES ---
...
Select an option: 5

 1. Account Services
 2. Bill Payments
 3. Ticket Reservation
 4. Settings
 5. Exit Application

Select an option: 5

1. Yes
2. No
Are you sure you want to exit? 1

Thank you for using EASY CASH. Goodbye!
```

Note: the Mini Statement shows the raw amount entered ($12000), not the
post-bonus total — `record_history` logs the amount the user typed, and
the $120 bonus is only ever visible in the balance update, not as a
separate history line (see
[docs/architecture/README.md](../docs/architecture/README.md#data-model)).
