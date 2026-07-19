##############################################################################
# EASY CASH - a text-based money transaction simulator written in
# MIPS Assembly for the MARS simulator.
#
# Features: secure login, balance tracking, deposits, withdrawals,
# utility bill payments (electricity / gas / internet), and ticket
# reservation.
##############################################################################

.data
    input1:             .space 20
    input2:             .space 20

    username:           .asciiz "Taha"
    password:           .asciiz "2025"
    balance:            .word   0

    ticket_prices:      .word   100, 125, 150, 175, 200

    login_banner:       .asciiz "\n===================== ACCOUNT LOGIN =====================\n"
    login_prompt:       .asciiz "\nEnter username: "
    password_prompt:    .asciiz "Enter password: "
    login_error:        .asciiz "\nInvalid credentials. Please try again.\n"

    welcome_banner:     .asciiz "\n===================================================\n            WELCOME TO EASY CASH\n===================================================\n"
    menu_prompt:        .asciiz "\n 1. Check Balance\n 2. Deposit Cash\n 3. Withdraw Cash\n 4. Pay Electricity Bill\n 5. Ticket Reservation\n 6. Pay Sui Gas Bill\n 7. Pay Internet Bill\n 9. Exit Application\n\nSelect an option: "
    invalid_option:     .asciiz "\nInvalid option. Please choose a number from the menu.\n"

    balance_prompt:     .asciiz "\nYour current balance is: $"
    deposit_prompt:     .asciiz "\nEnter amount to deposit: $"
    withdraw_prompt:    .asciiz "\nEnter amount to withdraw: $"
    insufficient_funds: .asciiz "\nInsufficient balance for this transaction.\n"

    confirm_yes_no:     .asciiz "\n1. Yes\n2. No\nProceed with payment? "
    elec_prompt:        .asciiz "Enter electricity bill amount: $"
    gas_prompt:         .asciiz "Enter Sui gas bill amount: $"
    internet_prompt:    .asciiz "Enter internet bill amount: $"
    bill_paid:          .asciiz "\nBill paid successfully!\n"
    bill_cancelled:     .asciiz "\nPayment cancelled.\n"

    ticket_menu:        .asciiz "\n 1. Economy            $100\n 2. Adv Economy         $125\n 3. Business Class      $150\n 4. First Class         $175\n 5. Private Room        $200\n\nSelect ticket class: "
    ticket_confirm:     .asciiz "\nConfirm ticket purchase? "
    ticket_purchased:   .asciiz "\nTicket purchased successfully!\n"
    ticket_invalid:     .asciiz "\nInvalid ticket class selected.\n"

    exit_message:       .asciiz "\nThank you for using EASY CASH. Goodbye!\n"

.text
.globl main

main:
    j login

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
    j    login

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
    beq  $s0, 9, exit_app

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
    lw   $t0, balance
    add  $t0, $t0, $v0
    sw   $t0, balance
    j    show_balance

# ---------------- WITHDRAW ----------------
withdraw_cash:
    la   $a0, withdraw_prompt
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    lw   $t0, balance
    sub  $t1, $t0, $v0
    bltz $t1, withdraw_failed
    sw   $t1, balance
    j    show_balance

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
    jal  deduct_balance
    beq  $v0, 1, bill_success
    j    bill_insufficient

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
    jal  deduct_balance
    beq  $v0, 1, bill_success
    j    bill_insufficient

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
    jal  deduct_balance
    beq  $v0, 1, bill_success
    j    bill_insufficient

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

    jal  deduct_balance
    beq  $v0, 1, ticket_success
    j    bill_insufficient

ticket_success:
    la   $a0, ticket_purchased
    li   $v0, 4
    syscall
    j    show_balance

ticket_bad:
    la   $a0, ticket_invalid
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
