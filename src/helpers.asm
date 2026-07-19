##############################################################################
# helpers.asm - EASY CASH ticket reservation, shared subroutines, and exit
#
# ticket_reservation is a standalone feature (like submenus.asm's routines,
# it pushes/pops $ra so main.asm can jal straight into it). deduct_balance,
# record_history, print_balance, and string_equals are leaf helpers shared
# by main.asm and submenus.asm. confirm_exit / exit_app close the program.
##############################################################################

.globl ticket_reservation
.globl confirm_exit
.globl deduct_balance
.globl record_history
.globl print_balance
.globl string_equals

.text

# ============================================================
# TICKET RESERVATION
# ============================================================
ticket_reservation:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)

    la   $a0, ticket_menu
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s1, $v0

    blt  $s1, 1, tr_bad
    bgt  $s1, 5, tr_bad

    la   $a0, ticket_confirm
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, tr_declined

    la   $t0, ticket_prices
    sll  $t1, $s1, 2
    sub  $t1, $t1, 4
    add  $t0, $t0, $t1
    lw   $v0, ($t0)
    move $t6, $v0

    jal  deduct_balance
    beq  $v0, 1, tr_success
    j    tr_insufficient

tr_success:
    li   $a0, 6
    move $a1, $t6
    jal  record_history
    la   $a0, ticket_purchased
    li   $v0, 4
    syscall
    jal  print_balance
    j    tr_exit

tr_bad:
    la   $a0, ticket_invalid
    li   $v0, 4
    syscall
    j    tr_exit

tr_declined:
    la   $a0, bill_cancelled
    li   $v0, 4
    syscall
    j    tr_exit

tr_insufficient:
    la   $a0, insufficient_funds
    li   $v0, 4
    syscall
    j    tr_exit

tr_exit:
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra

# ============================================================
# SHARED HELPERS
# ============================================================

# deduct_balance: $v0 (in) = amount to deduct; returns $v0 = 1 on success, 0 on failure
deduct_balance:
    lw   $t0, balance
    sub  $t1, $t0, $v0
    bltz $t1, deduct_fail
    sw   $t1, balance
    li   $v0, 1
    jr   $ra
deduct_fail:
    li   $v0, 0
    jr   $ra

# record_history: $a0 = type code (1..7), $a1 = amount; logs up to 10 entries
record_history:
    lw   $t0, history_count
    bge  $t0, 10, record_done
    la   $t1, history_types
    sll  $t2, $t0, 2
    add  $t1, $t1, $t2
    sw   $a0, ($t1)
    la   $t1, history_amounts
    add  $t1, $t1, $t2
    sw   $a1, ($t1)
    addi $t0, $t0, 1
    sw   $t0, history_count
record_done:
    jr   $ra

# print_balance: prints current balance and a low-balance notice if applicable
print_balance:
    la   $a0, balance_prompt
    li   $v0, 4
    syscall
    lw   $a0, balance
    li   $v0, 1
    syscall
    lw   $t0, balance
    lw   $t1, low_balance_threshold
    bge  $t0, $t1, print_balance_done
    la   $a0, low_balance_msg
    li   $v0, 4
    syscall
print_balance_done:
    jr   $ra

# string_equals: a0 = reference string (null-terminated), a1 = input buffer (newline-terminated)
# returns v0 = 1 if equal, 0 if not equal
string_equals:
    lb   $t0, ($a0)
    lb   $t1, ($a1)
    beq  $t0, 0, se_ref_end
    bne  $t0, $t1, se_not_equal
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j    string_equals
se_ref_end:
    beq  $t1, 10, se_equal
se_not_equal:
    li   $v0, 0
    jr   $ra
se_equal:
    li   $v0, 1
    jr   $ra

# ============================================================
# EXIT / CONFIRM EXIT
# ============================================================
confirm_exit:
    la   $a0, exit_confirm_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    beq  $v0, 1, exit_app
    la   $a0, exit_cancelled_msg
    li   $v0, 4
    syscall
    jr   $ra

exit_app:
    la   $a0, exit_message
    li   $v0, 4
    syscall
    li   $v0, 10
    syscall
