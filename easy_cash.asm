##############################################################################
# EASY CASH - a text-based money transaction simulator written in
# MIPS Assembly for the MARS simulator.
#
# Features: secure login with attempt lockout, password change, balance
# tracking, deposits, withdrawals (with a per-transaction limit), utility
# bill payments (electricity / gas / internet / mobile top-up), ticket
# reservation, and a mini transaction-history statement.
##############################################################################

.data
    input1:             .space 20
    input2:             .space 20

    username:           .asciiz "Taha"
    default_password:   .asciiz "2025"
    password:           .space  20
    balance:            .word   0
    login_attempts:     .word   0

    ticket_prices:      .word   100, 125, 150, 175, 200
    withdraw_limit:     .word   50000

    # ---- transaction history (up to 10 entries) ----
    history_types:      .space  40
    history_amounts:    .space  40
    history_count:      .word   0

    type_labels:        .word   lbl_deposit, lbl_withdraw, lbl_electricity, lbl_gas, lbl_internet, lbl_ticket, lbl_mobile
    lbl_deposit:        .asciiz "Deposit         "
    lbl_withdraw:       .asciiz "Withdrawal      "
    lbl_electricity:    .asciiz "Electricity Bill"
    lbl_gas:            .asciiz "Sui Gas Bill    "
    lbl_internet:       .asciiz "Internet Bill   "
    lbl_ticket:         .asciiz "Ticket Purchase "
    lbl_mobile:         .asciiz "Mobile Top-up   "

    login_banner:       .asciiz "\n===================== ACCOUNT LOGIN =====================\n"
    login_prompt:       .asciiz "\nEnter username: "
    password_prompt:    .asciiz "Enter password: "
    login_error:        .asciiz "\nInvalid credentials. Please try again.\n"
    lockout_message:    .asciiz "\nToo many failed login attempts. Exiting for security.\n"

    welcome_banner:     .asciiz "\n===================================================\n            WELCOME TO EASY CASH\n===================================================\n"
    menu_prompt:        .asciiz "\n 1. Check Balance\n 2. Deposit Cash\n 3. Withdraw Cash\n 4. Pay Electricity Bill\n 5. Ticket Reservation\n 6. Pay Sui Gas Bill\n 7. Pay Internet Bill\n 8. Mobile Balance Top-up\n 9. Change Password\n 10. View Mini Statement\n 11. Exit Application\n\nSelect an option: "
    invalid_option:     .asciiz "\nInvalid option. Please choose a number from the menu.\n"

    balance_prompt:     .asciiz "\nYour current balance is: $"
    deposit_prompt:     .asciiz "\nEnter amount to deposit: $"
    withdraw_prompt:    .asciiz "\nEnter amount to withdraw: $"
    insufficient_funds: .asciiz "\nInsufficient balance for this transaction.\n"
    withdraw_limit_msg: .asciiz "\nAmount exceeds the per-transaction withdrawal limit ($50000).\n"

    confirm_yes_no:     .asciiz "\n1. Yes\n2. No\nProceed with payment? "
    elec_prompt:        .asciiz "Enter electricity bill amount: $"
    gas_prompt:         .asciiz "Enter Sui gas bill amount: $"
    internet_prompt:    .asciiz "Enter internet bill amount: $"
    mobile_prompt:      .asciiz "Enter mobile top-up amount: $"
    bill_paid:          .asciiz "\nBill paid successfully!\n"
    bill_cancelled:     .asciiz "\nPayment cancelled.\n"

    ticket_menu:        .asciiz "\n 1. Economy            $100\n 2. Adv Economy         $125\n 3. Business Class      $150\n 4. First Class         $175\n 5. Private Room        $200\n\nSelect ticket class: "
    ticket_confirm:     .asciiz "\nConfirm ticket purchase? "
    ticket_purchased:   .asciiz "\nTicket purchased successfully!\n"
    ticket_invalid:     .asciiz "\nInvalid ticket class selected.\n"

    change_pw_current:  .asciiz "\nEnter current password: "
    change_pw_new:      .asciiz "Enter new password: "
    change_pw_ok:       .asciiz "\nPassword updated successfully.\n"
    change_pw_bad_msg:  .asciiz "\nCurrent password incorrect. Password not changed.\n"

    statement_header:   .asciiz "\n----------------- MINI STATEMENT -----------------\n"
    statement_footer:   .asciiz   "---------------------------------------------------\n"
    statement_amount:   .asciiz "  $"
    no_history_msg:     .asciiz "\nNo transactions recorded yet.\n"
    newline_str:        .asciiz "\n"

    exit_message:       .asciiz "\nThank you for using EASY CASH. Goodbye!\n"

.text
.globl main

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

# ---------------- LOGIN ----------------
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

    j    account_menu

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

# ---------------- MAIN MENU ----------------
account_menu:
    la   $a0, welcome_banner
    li   $v0, 4
    syscall

    la   $a0, menu_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s0, $v0

    beq  $s0, 1, show_balance
    beq  $s0, 2, deposit_cash
    beq  $s0, 3, withdraw_cash
    beq  $s0, 4, pay_electricity
    beq  $s0, 5, buy_ticket
    beq  $s0, 6, pay_gas
    beq  $s0, 7, pay_internet
    beq  $s0, 8, pay_mobile
    beq  $s0, 9, change_password
    beq  $s0, 10, mini_statement
    beq  $s0, 11, exit_app

    la   $a0, invalid_option
    li   $v0, 4
    syscall
    j    account_menu

# ---------------- BALANCE ----------------
show_balance:
    la   $a0, balance_prompt
    li   $v0, 4
    syscall
    lw   $a0, balance
    li   $v0, 1
    syscall
    j    account_menu

# ---------------- DEPOSIT ----------------
deposit_cash:
    la   $a0, deposit_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t2, $v0
    lw   $t0, balance
    add  $t0, $t0, $t2
    sw   $t0, balance
    li   $a0, 1
    move $a1, $t2
    jal  record_history
    j    show_balance

# ---------------- WITHDRAW ----------------
withdraw_cash:
    la   $a0, withdraw_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t2, $v0
    lw   $t3, withdraw_limit
    bgt  $t2, $t3, withdraw_limit_exceeded
    lw   $t0, balance
    sub  $t1, $t0, $t2
    bltz $t1, withdraw_failed
    sw   $t1, balance
    li   $a0, 2
    move $a1, $t2
    jal  record_history
    j    show_balance

withdraw_limit_exceeded:
    la   $a0, withdraw_limit_msg
    li   $v0, 4
    syscall
    j    account_menu

withdraw_failed:
    la   $a0, insufficient_funds
    li   $v0, 4
    syscall
    j    account_menu

# ---------------- BILL PAYMENTS ----------------
pay_electricity:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bill_declined
    la   $a0, elec_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, elec_paid
    j    bill_insufficient
elec_paid:
    li   $a0, 3
    move $a1, $t6
    jal  record_history
    j    bill_success

pay_gas:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bill_declined
    la   $a0, gas_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, gas_paid
    j    bill_insufficient
gas_paid:
    li   $a0, 4
    move $a1, $t6
    jal  record_history
    j    bill_success

pay_internet:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bill_declined
    la   $a0, internet_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, internet_paid
    j    bill_insufficient
internet_paid:
    li   $a0, 5
    move $a1, $t6
    jal  record_history
    j    bill_success

pay_mobile:
    la   $a0, confirm_yes_no
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bill_declined
    la   $a0, mobile_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $t6, $v0
    jal  deduct_balance
    beq  $v0, 1, mobile_paid
    j    bill_insufficient
mobile_paid:
    li   $a0, 7
    move $a1, $t6
    jal  record_history
    j    bill_success

bill_success:
    la   $a0, bill_paid
    li   $v0, 4
    syscall
    j    show_balance

bill_declined:
    la   $a0, bill_cancelled
    li   $v0, 4
    syscall
    j    account_menu

bill_insufficient:
    la   $a0, insufficient_funds
    li   $v0, 4
    syscall
    j    account_menu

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

# ---------------- TICKET RESERVATION ----------------
buy_ticket:
    la   $a0, ticket_menu
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s1, $v0

    blt  $s1, 1, ticket_bad
    bgt  $s1, 5, ticket_bad

    la   $a0, ticket_confirm
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    bne  $v0, 1, bill_declined

    la   $t0, ticket_prices
    sll  $t1, $s1, 2
    sub  $t1, $t1, 4
    add  $t0, $t0, $t1
    lw   $v0, ($t0)
    move $t6, $v0

    jal  deduct_balance
    beq  $v0, 1, ticket_success
    j    bill_insufficient

ticket_success:
    li   $a0, 6
    move $a1, $t6
    jal  record_history
    la   $a0, ticket_purchased
    li   $v0, 4
    syscall
    j    show_balance

ticket_bad:
    la   $a0, ticket_invalid
    li   $v0, 4
    syscall
    j    account_menu

# ---------------- CHANGE PASSWORD ----------------
change_password:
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
    beq  $v0, 0, change_pw_bad

    la   $a0, change_pw_new
    li   $v0, 4
    syscall
    la   $a0, input2
    li   $a1, 20
    li   $v0, 8
    syscall

    la   $a0, input2
    la   $a1, password
copy_pw_loop:
    lb   $t0, ($a0)
    beq  $t0, 10, copy_pw_done
    beq  $t0, 0, copy_pw_done
    sb   $t0, ($a1)
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j    copy_pw_loop
copy_pw_done:
    sb   $zero, ($a1)
    la   $a0, change_pw_ok
    li   $v0, 4
    syscall
    j    account_menu

change_pw_bad:
    la   $a0, change_pw_bad_msg
    li   $v0, 4
    syscall
    j    account_menu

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

# ---------------- MINI STATEMENT ----------------
mini_statement:
    lw   $t0, history_count
    beq  $t0, 0, no_history

    la   $a0, statement_header
    li   $v0, 4
    syscall
    li   $t1, 0

ms_loop:
    bge  $t1, $t0, ms_done

    la   $t2, history_types
    sll  $t3, $t1, 2
    add  $t2, $t2, $t3
    lw   $t4, ($t2)

    la   $t2, history_amounts
    add  $t2, $t2, $t3
    lw   $t5, ($t2)

    la   $t2, type_labels
    sub  $t6, $t4, 1
    sll  $t6, $t6, 2
    add  $t2, $t2, $t6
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
    j    ms_loop

ms_done:
    la   $a0, statement_footer
    li   $v0, 4
    syscall
    j    account_menu

no_history:
    la   $a0, no_history_msg
    li   $v0, 4
    syscall
    j    account_menu

# ---------------- EXIT ----------------
exit_app:
    la   $a0, exit_message
    li   $v0, 4
    syscall
    li   $v0, 10
    syscall

# ---------------- STRING COMPARE ----------------
# a0 = reference string (null-terminated), a1 = input buffer (newline-terminated)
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
