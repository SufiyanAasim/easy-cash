# Contributing

This is a small personal/educational project, but it follows the same
conventions as larger repos so contributions (including from future-me)
stay easy to review.

## Getting set up

1. Install [MARS](http://courses.missouristate.edu/kenvollmar/mars/) (`Mars.jar`, needs a JRE).
2. Open all four files in `src/` as tabs in MARS.
3. Enable **Settings → "Assemble all files in directory"** (one-time).
4. Assemble (`F3`) and run (`F5`).

See [docs/testing/README.md](docs/testing/README.md) for the manual test
scenarios to run before opening a pull request.

## Branch naming

| Pattern | Use for |
|---|---|
| `feature/<name>` | New functionality (e.g. `feature/multi-account`) |
| `bugfix/<name>` | Non-urgent bug fixes |
| `hotfix/<name>` | Urgent fixes against `main` |
| `refactor/<name>` | Internal restructuring, no behavior change |
| `docs/<name>` | Documentation-only changes |
| `test/<name>` | Test additions/changes only |

This repo currently develops directly on `main` (it's a small solo
project); the table above is the convention to switch to if/when
parallel work needs its own branches.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat(submenus): add loyalty points to ticket purchases
fix(helpers): correct stack imbalance in confirm_exit
docs(readme): clarify multi-file assembly steps
refactor(main): simplify login dispatch
test(plan): add mobile top-up scenario
chore(gitattributes): normalize line endings
```

Common types: `feat`, `fix`, `docs`, `refactor`, `perf`, `style`, `build`,
`ci`, `test`, `chore`, `revert`. The scope in parentheses is optional —
use the module name (`main`, `submenus`, `helpers`, `data`) when it helps.

## Pull requests

Title using the same convention as commits, e.g. `feat(submenus): add loyalty points`.
Describe what changed and why, list the manual test scenarios you ran
(see [docs/testing/README.md](docs/testing/README.md)), and call out any
breaking changes explicitly (e.g. a changed menu number, a renamed label
that affects `.globl` exports).

## Suggested labels

For anyone triaging issues on this repo:

`bug`, `feature`, `enhancement`, `documentation`, `duplicate`,
`good first issue`, `help wanted`, `invalid`, `question`, `security`,
`performance`, `refactor`, `breaking change`, `priority-high`,
`priority-medium`, `priority-low`

## Versioning and releases

See [RELEASE.md](RELEASE.md) for how versions and releases work in this
repo.
