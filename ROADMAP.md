# Roadmap

## Done

- ✅ Working login, balance, deposit/withdraw, bill payments, ticket reservation (`v1.0.1-Fetch`)
- ✅ Login lockout, password change, mobile top-up, withdrawal limit, mini statement (`v1.0.2-Decode`)
- ✅ Nested Main Menu → submenu architecture, deposit bonus, low-balance alerts, account info, confirm-exit (`v1.0.3-Execute`)
- ✅ Split into `src/data.asm`, `src/main.asm`, `src/submenus.asm`, `src/helpers.asm`

## Under consideration

- Persistent storage — write balance/history to a file instead of resetting on every run (MARS supports file syscalls, so this is feasible without leaving the simulator)
- Multiple user accounts instead of one hardcoded username
- A circular/overwriting transaction history buffer instead of capping at 10 entries and refusing new entries
- A minimal GUI front end (outside MARS) that shells out to the assembled program

## Explicitly out of scope

- Real financial integration, network access, or persistent secrets — this is a simulator-only educational project, not a real banking application (see [SECURITY.md](SECURITY.md))
- Docker/cloud deployment — there's nothing to deploy; the program runs inside MARS

Have a suggestion? Open a [feature request](.github/ISSUE_TEMPLATE/feature_request.md).
