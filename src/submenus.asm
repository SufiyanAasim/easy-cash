##############################################################################
# submenus.asm - EASY CASH interactive submenus
#
# Account Services (balance / deposit / withdraw / mini statement),
# Bill Payments (electricity / gas / internet / mobile top-up), and
# Settings (change password / account info / clear history). Each is a
# real callable subroutine: it pushes $ra on entry and pops it right
# before jr $ra, so main.asm can jal in and resume its own loop after
# "Back to Main Menu" is chosen.
##############################################################################

.globl account_services_menu
.globl bill_payments_menu
.globl settings_menu

.text

# ============================================================
# ACCOUNT SERVICES SUBMENU
# ============================================================
account_services_menu:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)
as_loop:
    la   $a0, account_services_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s2, $v0

    beq  $s2, 1, as_balance
    beq  $s2, 2, as_deposit
    beq  $s2, 3, as_withdraw
    beq  $s2, 4, as_statement
    beq  $s2, 5, as_back

    la   $a0, invalid_option
    li   $v0, 4
    syscall
    j    as_loop

as_balance:
    jal  print_balance
    j    as_loop

as_deposit:
    la   $a0, deposit_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    lw   $t3, max_deposit_limit
    bgt  $t6, $t3, as_deposit_too_large

    lw   $t0, balance
    add  $t0, $t0, $t6
    lw   $t4, deposit_bonus_threshold
    blt  $t6, $t4, as_deposit_store

    li   $t7, 100
    div  $t6, $t7
    mflo $t8
    add  $t0, $t0, $t8
    sw   $t0, balance
    la   $a0, deposit_bonus_msg
    li   $v0, 4
    syscall
    move $a0, $t8
    li   $v0, 1
    syscall
    la   $a0, deposit_bonus_msg2
    li   $v0, 4
    syscall
    j    as_deposit_record

as_deposit_store:
    sw   $t0, balance

as_deposit_record:
    li   $a0, 1
    move $a1, $t6
    jal  record_history
    jal  print_balance
    j    as_loop

as_deposit_too_large:
    la   $a0, max_deposit_msg
    li   $v0, 4
    syscall
    j    as_loop

as_withdraw:
    la   $a0, withdraw_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    lw   $t3, withdraw_limit
    bgt  $t6, $t3, as_withdraw_limit

    lw   $t0, balance
    sub  $t1, $t0, $t6
    bltz $t1, as_withdraw_insufficient
    sw   $t1, balance
    li   $a0, 2
    move $a1, $t6
    jal  record_history
    jal  print_balance
    j    as_loop

as_withdraw_limit:
    la   $a0, withdraw_limit_msg
    li   $v0, 4
    syscall
    j    as_loop

as_withdraw_insufficient:
    la   $a0, insufficient_funds
    li   $v0, 4
    syscall
    j    as_loop

as_statement:
    lw   $t0, history_count
    beq  $t0, 0, as_no_history
    la   $a0, statement_header
    li   $v0, 4
    syscall
    li   $t1, 0
as_stmt_loop:
    bge  $t1, $t0, as_stmt_done
    la   $t2, history_types
    sll  $t3, $t1, 2
    add  $t2, $t2, $t3
    lw   $t4, ($t2)
    la   $t2, history_amounts
    add  $t2, $t2, $t3
    lw   $t5, ($t2)
    la   $t2, type_labels
    sub  $t9, $t4, 1
    sll  $t9, $t9, 2
    add  $t2, $t2, $t9
    lw   $a0, ($t2)
    li   $v0, 4
    syscall
    la   $a0, statement_amount
    li   $v0, 4
    syscall
    move $a0, $t5
    li   $v0, 1
    syscall
    la   $a0, newline_str
    li   $v0, 4
    syscall
    addi $t1, $t1, 1
    j    as_stmt_loop
as_stmt_done:
    la   $a0, statement_footer
    li   $v0, 4
    syscall
    j    as_loop
as_no_history:
    la   $a0, no_history_msg
    li   $v0, 4
    syscall
    j    as_loop

as_back:
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra

# ============================================================
# BILL PAYMENTS SUBMENU
# ============================================================
bill_payments_menu:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)
bp_loop:
    la   $a0, bill_payments_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s3, $v0

    beq  $s3, 1, bp_electricity
    beq  $s3, 2, bp_gas
    beq  $s3, 3, bp_internet
    beq  $s3, 4, bp_mobile
    beq  $s3, 5, bp_back

    la   $a0, invalid_option
    li   $v0, 4
    syscall
    j    bp_loop

bp_electricity:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bp_declined
    la   $a0, elec_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, bp_elec_paid
    j    bp_insufficient
bp_elec_paid:
    li   $a0, 3
    move $a1, $t6
    jal  record_history
    j    bp_paid

bp_gas:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bp_declined
    la   $a0, gas_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, bp_gas_paid
    j    bp_insufficient
bp_gas_paid:
    li   $a0, 4
    move $a1, $t6
    jal  record_history
    j    bp_paid

bp_internet:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bp_declined
    la   $a0, internet_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, bp_internet_paid
    j    bp_insufficient
bp_internet_paid:
    li   $a0, 5
    move $a1, $t6
    jal  record_history
    j    bp_paid

bp_mobile:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bp_declined
    la   $a0, mobile_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, bp_mobile_paid
    j    bp_insufficient
bp_mobile_paid:
    li   $a0, 7
    move $a1, $t6
    jal  record_history
    j    bp_paid

bp_paid:
    la   $a0, bill_paid
    li   $v0, 4
    syscall
    jal  print_balance
    j    bp_loop

bp_declined:
    la   $a0, bill_cancelled
    li   $v0, 4
    syscall
    j    bp_loop

bp_insufficient:
    la   $a0, insufficient_funds
    li   $v0, 4
    syscall
    j    bp_loop

bp_back:
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra

# ============================================================
# SETTINGS SUBMENU
# ============================================================
settings_menu:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)
st_loop:
    la   $a0, settings_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s4, $v0

    beq  $s4, 1, st_change_password
    beq  $s4, 2, st_view_info
    beq  $s4, 3, st_clear_history
    beq  $s4, 4, st_back

    la   $a0, invalid_option
    li   $v0, 4
    syscall
    j    st_loop

st_change_password:
    la   $a0, change_pw_current
    li   $v0, 4
    syscall
    la   $a0, input2
    li   $a1, 20
    li   $v0, 8
    syscall

    la   $a0, password
    la   $a1, input2
    jal  string_equals
    beq  $v0, 0, st_change_pw_bad

    la   $a0, change_pw_new
    li   $v0, 4
    syscall
    la   $a0, input2
    li   $a1, 20
    li   $v0, 8
    syscall

    la   $a0, input2
    la   $a1, password
st_copy_pw_loop:
    lb   $t0, ($a0)
    beq  $t0, 10, st_copy_pw_done
    beq  $t0, 0, st_copy_pw_done
    sb   $t0, ($a1)
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j    st_copy_pw_loop
st_copy_pw_done:
    sb   $zero, ($a1)
    la   $a0, change_pw_ok
    li   $v0, 4
    syscall
    j    st_loop

st_change_pw_bad:
    la   $a0, change_pw_bad_msg
    li   $v0, 4
    syscall
    j    st_loop

st_view_info:
    la   $a0, account_info_header
    li   $v0, 4
    syscall
    la   $a0, account_info_user_label
    li   $v0, 4
    syscall
    la   $a0, username
    li   $v0, 4
    syscall
    la   $a0, newline_str
    li   $v0, 4
    syscall
    la   $a0, account_info_id_label
    li   $v0, 4
    syscall
    la   $a0, account_number
    li   $v0, 4
    syscall
    la   $a0, account_info_bal_label
    li   $v0, 4
    syscall
    lw   $a0, balance
    li   $v0, 1
    syscall
    la   $a0, newline_str
    li   $v0, 4
    syscall
    la   $a0, account_info_footer
    li   $v0, 4
    syscall
    j    st_loop

st_clear_history:
    sw   $zero, history_count
    la   $a0, history_cleared_msg
    li   $v0, 4
    syscall
    j    st_loop

st_back:
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra
