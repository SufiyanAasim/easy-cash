# Troubleshooting

## "Undefined symbol" / "Label ... used but not defined" on assemble

Almost always means MARS assembled only one of the four files instead
of all of them together. Fix:

1. Open **all four** files (`src/data.asm`, `src/main.asm`, `src/submenus.asm`, `src/helpers.asm`) as tabs in the same MARS window.
2. **Settings menu → check "Assemble all files in directory"**.
3. Re-assemble (`F3`).

MARS only links files together when that setting is on *and* they live
in the same directory — which they do (`src/`).

## "'main': label ... conflicts with a previous definition" (or similar duplicate-label error)

Two files define the same label name. Run `python scripts/verify_asm.py`
— it reports duplicate label definitions across files by name.

## Program starts but a menu option jumps somewhere wrong / "Back to Main Menu" doesn't work

Likely a `$ra` (return address) getting clobbered. If you added a new
`jal` call inside `account_services_menu`, `bill_payments_menu`,
`settings_menu`, or `ticket_reservation`, make sure that routine still
has the push (`addi $sp,$sp,-4` / `sw $ra,0($sp)`) at entry and the pop
(`lw $ra,0($sp)` / `addi $sp,$sp,4`) immediately before every `jr $ra`.
`scripts/verify_asm.py` checks the push/pop *counts* match, but it
can't check that they're in the right place relative to your new code —
see [docs/architecture/README.md](../architecture/README.md#why-the-stack-discipline-matters).

## Login always fails even with the right credentials

The demo credentials are case-sensitive and read via MARS's
read-string syscall (8), which includes the trailing newline in the
buffer — this is already handled by `string_equals` in
`src/helpers.asm`, but if you're typing input with trailing spaces
(some terminals/IDE consoles add one), that will fail the comparison.
Use MARS's own console, not a redirected external terminal, when in doubt.

## "Runtime exception... address out of range" on a `lw`/`sw`

Usually an off-by-one in a computed address (e.g. ticket price lookup,
transaction history indexing). Check the index math against
[docs/architecture/README.md](../architecture/README.md#data-model) —
array indices in this codebase are consistently zero-based internally
even though menu options are shown to the user as 1-based.
