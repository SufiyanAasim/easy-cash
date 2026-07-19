##############################################################################
# data.asm - EASY CASH data segment
#
# All buffers, constants, and message strings used across the program.
# Every label here is declared .globl so main.asm / submenus.asm / helpers.asm
# can reference it directly (MARS resolves cross-file symbols when all four
# .asm files are assembled together - see README.md).
##############################################################################

.globl input1
.globl input2
.globl username
.globl account_number
.globl default_password
.globl password
.globl balance
.globl login_attempts
.globl ticket_prices
.globl withdraw_limit
.globl max_deposit_limit
.globl deposit_bonus_threshold
.globl low_balance_threshold
.globl history_types
.globl history_amounts
.globl history_count
.globl type_labels
.globl lbl_deposit
.globl lbl_withdraw
.globl lbl_electricity
.globl lbl_gas
.globl lbl_internet
.globl lbl_ticket
.globl lbl_mobile
.globl login_banner
.globl login_prompt
.globl password_prompt
.globl login_error
.globl lockout_message
.globl welcome_banner
.globl main_menu_prompt
.globl account_services_prompt
.globl bill_payments_prompt
.globl settings_prompt
.globl invalid_option
.globl balance_prompt
.globl low_balance_msg
.globl deposit_prompt
.globl deposit_bonus_msg
.globl deposit_bonus_msg2
.globl max_deposit_msg
.globl withdraw_prompt
.globl insufficient_funds
.globl withdraw_limit_msg
.globl confirm_yes_no
.globl elec_prompt
.globl gas_prompt
.globl internet_prompt
.globl mobile_prompt
.globl bill_paid
.globl bill_cancelled
.globl ticket_menu
.globl ticket_confirm
.globl ticket_purchased
.globl ticket_invalid
.globl change_pw_current
.globl change_pw_new
.globl change_pw_ok
.globl change_pw_bad_msg
.globl account_info_header
.globl account_info_user_label
.globl account_info_id_label
.globl account_info_bal_label
.globl account_info_footer
.globl history_cleared_msg
.globl statement_header
.globl statement_footer
.globl statement_amount
.globl no_history_msg
.globl newline_str
.globl exit_confirm_prompt
.globl exit_cancelled_msg
.globl exit_message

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
