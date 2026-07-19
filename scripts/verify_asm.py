#!/usr/bin/env python3
"""Static verification for the EASY CASH multi-file MIPS source.

Checks that don't require running MARS:
  1. No label is defined in more than one file.
  2. Every jump/branch target resolves to a label defined somewhere.
  3. Every label referenced from a file other than the one that defines
     it has a matching .globl in its defining file.
  4. Stack push count (`addi $sp, $sp, -4`) equals pop count (`addi $sp,
     $sp, 4`) across all files, since a mismatch means some routine's
     `jr $ra` will return to the wrong place.

Exits 0 and prints "OK" when everything checks out, exits 1 and prints
each problem otherwise.
"""
import re
import sys
from pathlib import Path

JUMP_MNEMONICS = r"j|jal|beq|bne|bgt|blt|bge|ble|bltz|bgez"
STRING_LITERAL = re.compile(r'"[^"]*"')
LABEL_DEF = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$")
GLOBL_DECL = re.compile(r"^\.globl\s+([A-Za-z_][A-Za-z0-9_]*)", re.MULTILINE)
IDENT = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*\b")
JUMP_TARGET = re.compile(
    rf"\b(?:{JUMP_MNEMONICS})\s+(?:\$[a-z0-9]+,\s*)?(?:\$[a-z0-9]+,\s*)?"
    r"([A-Za-z_][A-Za-z0-9_]*)\s*$"
)
PUSH = re.compile(r"addi\s+\$sp,\s*\$sp,\s*-4")
POP = re.compile(r"addi\s+\$sp,\s*\$sp,\s*4\b")


def strip_strings(line):
    return STRING_LITERAL.sub('""', line)


def analyze(src_dir):
    files = sorted(src_dir.glob("*.asm"))
    if not files:
        print(f"No .asm files found in {src_dir}")
        return 1

    file_text = {f: f.read_text() for f in files}
    defined_in = {}
    globls_in = {}

    for f, text in file_text.items():
        for line in text.splitlines():
            m = LABEL_DEF.match(line.strip())
            if m:
                defined_in.setdefault(m.group(1), []).append(f)
        for m in GLOBL_DECL.finditer(text):
            globls_in.setdefault(m.group(1), []).append(f)

    problems = []

    # 1. duplicate label definitions
    dupes = {l: fs for l, fs in defined_in.items() if len(fs) > 1}
    for lbl, fs in dupes.items():
        problems.append(f"Label '{lbl}' defined in multiple files: {[f.name for f in fs]}")

    all_labels = set(defined_in)

    # 2 & 3. jump targets exist; cross-file refs are exported
    for f, text in file_text.items():
        for lineno, raw_line in enumerate(text.splitlines(), 1):
            line = strip_strings(raw_line)
            stripped = line.strip()
            if not stripped or stripped.startswith("#") or stripped.startswith("."):
                continue

            m = LABEL_DEF.match(stripped)
            rest = m.group(2) if m else stripped

            for tok in IDENT.findall(rest):
                if tok not in all_labels:
                    continue
                def_files = defined_in[tok]
                if f in def_files:
                    continue
                for df in def_files:
                    if tok not in globls_in or df not in globls_in.get(tok, []):
                        problems.append(
                            f"{f.name}:{lineno}: references '{tok}' (defined in "
                            f"{df.name}) but {df.name} has no '.globl {tok}'"
                        )

        for lineno, raw_line in enumerate(text.splitlines(), 1):
            m = JUMP_TARGET.search(raw_line)
            if m and m.group(1) not in all_labels:
                problems.append(f"{f.name}:{lineno}: jump/branch target '{m.group(1)}' is not defined anywhere")

    # 4. stack balance
    combined = "\n".join(file_text.values())
    pushes = len(PUSH.findall(combined))
    pops = len(POP.findall(combined))
    if pushes != pops:
        problems.append(f"Stack push/pop mismatch: {pushes} pushes vs {pops} pops")

    if problems:
        print(f"FAILED ({len(problems)} issue(s)):")
        for p in problems:
            print(f"  - {p}")
        return 1

    print(f"OK: {len(files)} files, {len(all_labels)} labels, {pushes} push/pop pairs balanced.")
    return 0


if __name__ == "__main__":
    default_dir = Path(__file__).resolve().parent.parent / "src"
    src_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else default_dir
    sys.exit(analyze(src_dir))
