##############################################################################
# EASY CASH - a text-based money transaction simulator written in
# MIPS Assembly for the MARS simulator.
#
# Features: secure login with attempt lockout, a nested menu system
# (Main Menu -> Account Services / Bill Payments / Settings), password
# change, balance tracking with low-balance alerts, deposits (with a
# bonus on large deposits) and withdrawals (both limit-checked), utility
# bill payments (electricity / gas / internet / mobile top-up), ticket
# reservation, account info, transaction history, and a confirm-before-
# exit prompt.
#
# TABLE OF CONTENTS
#   1. Data Segment .......................... .data
#   2. Program Entry (password init) ......... main
#   3. Login (attempt lockout) ............... login
#   4. Main Menu .............................. main_menu
#   5. Account Services Submenu ............... account_services_menu
#        - Check Balance / Deposit / Withdraw / Mini Statement
#   6. Bill Payments Submenu ................... bill_payments_menu
#        - Electricity / Sui Gas / Internet / Mobile Top-up
#   7. Ticket Reservation ...................... ticket_reservation
#   8. Settings Submenu ......................... settings_menu
#        - Change Password / View Account Info / Clear History
#   9. Shared Helpers ........................... deduct_balance,
#        record_history, print_balance, string_equals
#  10. Exit / Confirm Exit ..................... confirm_exit, exit_app
##############################################################################

# ============================================================
# 1. DATA SEGMENT
# ============================================================
.data
    input1:                .space 20
    input2:                .space 20

    username:              .asciiz "Taha"
    account_number:        .asciiz "EC-0001-2025"
    default_password:      .asciiz "2025"
    password:              .space  20
    balance:                .word   0
    login_attempts:        .word   0

    ticket_prices:         .word   100, 125, 150, 175, 200
    withdraw_limit:        .word   50000
    max_deposit_limit:     .word   100000
    deposit_bonus_threshold: .word 10000
    low_balance_threshold: .word   500

    # ---- transaction history (up to 10 entries) ----
    history_types:         .space  40
    history_amounts:       .space  40
    history_count:         .word   0

    type_labels:           .word   lbl_deposit, lbl_withdraw, lbl_electricity, lbl_gas, lbl_internet, lbl_ticket, lbl_mobile
    lbl_deposit:           .asciiz "Deposit         "
    lbl_withdraw:          .asciiz "Withdrawal      "
    lbl_electricity:       .asciiz "Electricity Bill"
    lbl_gas:               .asciiz "Sui Gas Bill    "
    lbl_internet:          .asciiz "Internet Bill   "
    lbl_ticket:            .asciiz "Ticket Purchase "
    lbl_mobile:            .asciiz "Mobile Top-up   "

    login_banner:          .asciiz "\n===================== ACCOUNT LOGIN =====================\n"
    login_prompt:          .asciiz "\nEnter username: "
    password_prompt:       .asciiz "Enter password: "
    login_error:           .asciiz "\nInvalid credentials. Please try again.\n"
    lockout_message:       .asciiz "\nToo many failed login attempts. Exiting for security.\n"

    welcome_banner:        .asciiz "\n===================================================\n            WELCOME TO EASY CASH\n===================================================\n"
    main_menu_prompt:      .asciiz "\n 1. Account Services\n 2. Bill Payments\n 3. Ticket Reservation\n 4. Settings\n 5. Exit Application\n\nSelect an option: "
    account_services_prompt: .asciiz "\n--- ACCOUNT SERVICES ---\n 1. Check Balance\n 2. Deposit Cash\n 3. Withdraw Cash\n 4. Mini Statement\n 5. Back to Main Menu\n\nSelect an option: "
    bill_payments_prompt:  .asciiz "\n--- BILL PAYMENTS ---\n 1. Electricity Bill\n 2. Sui Gas Bill\n 3. Internet Bill\n 4. Mobile Top-up\n 5. Back to Main Menu\n\nSelect an option: "
    settings_prompt:       .asciiz "\n--- SETTINGS ---\n 1. Change Password\n 2. View Account Info\n 3. Clear Transaction History\n 4. Back to Main Menu\n\nSelect an option: "
    invalid_option:        .asciiz "\nInvalid option. Please choose a number from the menu.\n"

    balance_prompt:        .asciiz "\nYour current balance is: $"
    low_balance_msg:       .asciiz "Notice: your balance is below the recommended minimum ($500).\n"
    deposit_prompt:        .asciiz "\nEnter amount to deposit: $"
    deposit_bonus_msg:     .asciiz "\nDeposit bonus of $"
    deposit_bonus_msg2:    .asciiz " applied for a large deposit!\n"
    max_deposit_msg:       .asciiz "\nDeposit exceeds the maximum allowed per transaction ($100000).\n"
    withdraw_prompt:       .asciiz "\nEnter amount to withdraw: $"
    insufficient_funds:    .asciiz "\nInsufficient balance for this transaction.\n"
    withdraw_limit_msg:    .asciiz "\nAmount exceeds the per-transaction withdrawal limit ($50000).\n"

    confirm_yes_no:        .asciiz "\n1. Yes\n2. No\nProceed with payment? "
    elec_prompt:           .asciiz "Enter electricity bill amount: $"
    gas_prompt:            .asciiz "Enter Sui gas bill amount: $"
    internet_prompt:       .asciiz "Enter internet bill amount: $"
    mobile_prompt:         .asciiz "Enter mobile top-up amount: $"
    bill_paid:             .asciiz "\nBill paid successfully!\n"
    bill_cancelled:        .asciiz "\nPayment cancelled.\n"

    ticket_menu:           .asciiz "\n 1. Economy            $100\n 2. Adv Economy         $125\n 3. Business Class      $150\n 4. First Class         $175\n 5. Private Room        $200\n\nSelect ticket class: "
    ticket_confirm:        .asciiz "\nConfirm ticket purchase? "
    ticket_purchased:      .asciiz "\nTicket purchased successfully!\n"
    ticket_invalid:        .asciiz "\nInvalid ticket class selected.\n"

    change_pw_current:     .asciiz "\nEnter current password: "
    change_pw_new:         .asciiz "Enter new password: "
    change_pw_ok:          .asciiz "\nPassword updated successfully.\n"
    change_pw_bad_msg:     .asciiz "\nCurrent password incorrect. Password not changed.\n"

    account_info_header:   .asciiz "\n------------------- ACCOUNT INFO -------------------\n"
    account_info_user_label: .asciiz "Account Holder : "
    account_info_id_label: .asciiz "Account Number : "
    account_info_bal_label: .asciiz "Current Balance: $"
    account_info_footer:   .asciiz "-----------------------------------------------------\n"
    history_cleared_msg:   .asciiz "\nTransaction history cleared.\n"

    statement_header:      .asciiz "\n----------------- MINI STATEMENT -----------------\n"
    statement_footer:      .asciiz   "---------------------------------------------------\n"
    statement_amount:      .asciiz "  $"
    no_history_msg:        .asciiz "\nNo transactions recorded yet.\n"
    newline_str:           .asciiz "\n"

    exit_confirm_prompt:   .asciiz "\n1. Yes\n2. No\nAre you sure you want to exit? "
    exit_cancelled_msg:    .asciiz "\nExit cancelled. Returning to main menu.\n"
    exit_message:          .asciiz "\nThank you for using EASY CASH. Goodbye!\n"

.text
.globl main

# ============================================================
# 2. PROGRAM ENTRY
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
# 3. LOGIN (with attempt lockout)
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
# 4. MAIN MENU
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

# ============================================================
# 5. ACCOUNT SERVICES SUBMENU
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
# 6. BILL PAYMENTS SUBMENU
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
# 7. TICKET RESERVATION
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
# 8. SETTINGS SUBMENU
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

# ============================================================
# 9. SHARED HELPERS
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
# 10. EXIT / CONFIRM EXIT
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
