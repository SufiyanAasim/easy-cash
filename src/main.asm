##############################################################################
# main.asm - EASY CASH program entry, login, and top-level menu router
#
# Owns the actual entry point (main) and is the only file that needs to
# know all four submenu/helper entry points exist elsewhere: it dials out
# to them with jal and comes straight back to its own loop. All strings
# and shared state live in data.asm; deduct_balance/record_history/
# print_balance/string_equals/ticket_reservation/confirm_exit live in
# submenus.asm / helpers.asm.
##############################################################################

.globl main

.text

# ============================================================
# PROGRAM ENTRY
# ============================================================
main:
    la   $a0, default_password
    la   $a1, password
init_pw_loop:
    lb   $t0, ($a0)
    sb   $t0, ($a1)
    beq  $t0, 0, login
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j    init_pw_loop

# ============================================================
# LOGIN (with attempt lockout)
# ============================================================
login:
    la   $a0, login_banner
    li   $v0, 4
    syscall

    la   $a0, login_prompt
    li   $v0, 4
    syscall
    la   $a0, input1
    li   $a1, 20
    li   $v0, 8
    syscall

    la   $a0, password_prompt
    li   $v0, 4
    syscall
    la   $a0, input2
    li   $a1, 20
    li   $v0, 8
    syscall

    la   $a0, username
    la   $a1, input1
    jal  string_equals
    beq  $v0, 0, login_failed

    la   $a0, password
    la   $a1, input2
    jal  string_equals
    beq  $v0, 0, login_failed

    j    main_menu

login_failed:
    la   $a0, login_error
    li   $v0, 4
    syscall
    lw   $t0, login_attempts
    addi $t0, $t0, 1
    sw   $t0, login_attempts
    bge  $t0, 3, lockout
    j    login

lockout:
    la   $a0, lockout_message
    li   $v0, 4
    syscall
    li   $v0, 10
    syscall

# ============================================================
# MAIN MENU
# ============================================================
main_menu:
    la   $a0, welcome_banner
    li   $v0, 4
    syscall
    la   $a0, main_menu_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s0, $v0

    beq  $s0, 1, mm_account
    beq  $s0, 2, mm_bills
    beq  $s0, 3, mm_tickets
    beq  $s0, 4, mm_settings
    beq  $s0, 5, mm_exit

    la   $a0, invalid_option
    li   $v0, 4
    syscall
    j    main_menu

mm_account:
    jal  account_services_menu
    j    main_menu
mm_bills:
    jal  bill_payments_menu
    j    main_menu
mm_tickets:
    jal  ticket_reservation
    j    main_menu
mm_settings:
    jal  settings_menu
    j    main_menu
mm_exit:
    jal  confirm_exit
    j    main_menu
