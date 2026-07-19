# Architecture

## Overview

EASY CASH is a single MIPS Assembly program split across four source
files that MARS assembles together into one running program (see
[Project Layout](../../README.md#project-layout)). There is no
process/network boundary between them — "architecture" here means
*call structure*, not services.

## Module map

```
src/data.asm       constants, buffers, message strings (no code)
src/main.asm       entry point, login, Main Menu router
src/submenus.asm   Account Services / Bill Payments / Settings submenus
src/helpers.asm    Ticket Reservation + shared subroutines + exit
```

`data.asm` has no dependencies. `main.asm`, `submenus.asm`, and
`helpers.asm` all reference labels from `data.asm`, and each other,
resolved at assemble time via `.globl` (MARS's multi-file symbol table
works like a linker across all files assembled together — see
[Troubleshooting](../troubleshooting/README.md) if a symbol doesn't
resolve).

## Control flow

```
main (src/main.asm)
  └─ login (lockout after 3 failed attempts)
       └─ main_menu                                   [loops]
            ├─ jal account_services_menu   (submenus.asm)  ─┐
            ├─ jal bill_payments_menu      (submenus.asm)   │ each pushes $ra,
            ├─ jal ticket_reservation      (helpers.asm)    │ loops internally,
            ├─ jal settings_menu           (submenus.asm)   │ pops + jr $ra to
            └─ jal confirm_exit            (helpers.asm)  ─┘ return to main_menu
```

### Why the stack discipline matters

`account_services_menu`, `bill_payments_menu`, `settings_menu`, and
`ticket_reservation` are all *non-leaf* routines: `main_menu` calls them
with `jal` (which sets `$ra` to the return address), but each of them
then makes further `jal` calls internally (to `deduct_balance`,
`record_history`, `print_balance`, `string_equals`) that overwrite
`$ra`. Without saving it, the routine would `jr $ra` to the wrong
place when the user selects "Back to Main Menu".

The fix used throughout: push `$ra` to the stack on entry —

```mips
addi $sp, $sp, -4
sw   $ra, 0($sp)
```

— loop freely, calling anything needed — and restore it immediately
before returning:

```mips
lw   $ra, 0($sp)
addi $sp, $sp, 4
jr   $ra
```

Leaf routines (`deduct_balance`, `record_history`, `print_balance`,
`string_equals`) never call anything else, so they don't need this and
just `jr $ra` directly.

## Register conventions used

| Register | Purpose |
|---|---|
| `$s0` | Main Menu selection |
| `$s1` | Ticket class selection (`ticket_reservation`) |
| `$s2` | Account Services submenu selection |
| `$s3` | Bill Payments submenu selection |
| `$s4` | Settings submenu selection |
| `$t6` | Amount that must survive across a `jal deduct_balance` / `jal record_history` call (both use `$t0`-`$t2` internally) |

## Data model

- `balance` — a single `.word`, no persistence between runs.
- `history_types` / `history_amounts` — two parallel 10-entry `.word`
  arrays (append-only; the 11th transaction in a session is silently
  not recorded — see [ROADMAP.md](../../ROADMAP.md)).
- `type_labels` — an address table (`.word label1, label2, ...`) used
  to print a transaction's type name without a long chain of branches.
