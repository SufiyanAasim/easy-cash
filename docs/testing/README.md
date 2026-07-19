# Testing

There is no automated unit-test framework for MIPS assembly running
inside MARS's GUI simulator, so this project uses two complementary
layers instead of one:

## 1. Static verification (`scripts/verify_asm.py`)

A Python script that parses all four `.asm` files and checks the things
that would otherwise only surface as a cryptic MARS assembler error or,
worse, a silent wrong jump at runtime:

- every label referenced by `j`/`jal`/`beq`/`bne`/`bgt`/`blt`/`bge`/`ble` resolves to a defined label somewhere in the four files
- no label is defined twice across files
- every label used from a file other than the one that defines it has a matching `.globl` in its defining file
- the number of stack pushes (`addi $sp, $sp, -4` / `sw $ra, 0($sp)`) equals the number of pops — a mismatch here means some code path will `jr $ra` to the wrong place

Run it from the repo root:

```bash
python scripts/verify_asm.py
```

This catches structural mistakes (typo'd label, forgot a `.globl`,
added a `jal` without balancing the stack) before you even open MARS.
It does **not** catch logic bugs (wrong branch condition, off-by-one in
a price lookup) — that's what the manual test plan is for.

## 2. Manual functional testing (MARS)

Because the program is interactive and console-driven, functional
testing means actually running it in MARS and walking through the
scenarios in [tests/MANUAL_TEST_PLAN.md](../../tests/MANUAL_TEST_PLAN.md).

Quick setup:

1. Open all four files in `src/` as tabs in MARS.
2. **Settings → "Assemble all files in directory"** (once).
3. Assemble (`F3`), run (`F5`).

See [examples/sample-session.md](../../examples/sample-session.md) for
what a full run's console output looks like, if you want a reference
to compare against.
