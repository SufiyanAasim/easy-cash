# Release Process

## Versioning

This project uses [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.

- **MAJOR** — breaking changes (e.g. a menu option renumbered/removed, a `.globl` export renamed or dropped)
- **MINOR** — new functionality (e.g. a new bill type, a new submenu)
- **PATCH** — bug fixes only, no behavior additions

## Release naming

Each tagged release pairs its semver number with a short suffix
describing the stage of work it represents, e.g. `v1.0.1-Fetch`. This
repo's three releases so far follow a "pipeline" theme rather than a
themed codename pool (space/ocean/mythology, etc.) — each name is the
verb for what that release actually did:

| Tag | Stage |
|---|---|
| `v1.0.1-Fetch` | Get the initial code/logic working from the source material |
| `v1.0.2-Decode` | Make the transaction logic understandable and functional |
| `v1.0.3-Execute` | The final, running transaction state |

Future releases can continue the theme (a verb describing what changed)
or drop the suffix entirely once the project is past its initial
build-out — either is fine as long as it's consistent within a given
project phase.

## Cutting a release

1. Confirm `src/*.asm` assembles cleanly (see [docs/testing/README.md](docs/testing/README.md)) and `scripts/verify_asm.py` passes.
2. Add a new `## [x.y.z] - YYYY-MM-DD` section to [CHANGELOG.md](CHANGELOG.md) following [Keep a Changelog](https://keepachangelog.com/).
3. Write the narrative release note at `docs/releases/vX.Y.Z-Name.md` (Overview, Objectives, Added, Changed, Architecture Progress, Compatibility, Contributors, Release Summary — see any existing file in `docs/releases/` as a template).
4. Add a row for it to the **App Versions** table in [README.md](README.md).
5. Commit both.
6. Tag: `git tag -a vX.Y.Z[-Name] -m "<one-line summary>"`.
7. Push the branch and the tag (`git push && git push --tags`) once a remote exists.

Three different documents cover three different needs, kept separate
on purpose:

| Document | Answers | Audience |
|---|---|---|
| [CHANGELOG.md](CHANGELOG.md) | What changed, tersely, in Keep-a-Changelog format | Someone scanning history across many versions at once |
| `docs/releases/vX.Y.Z-Name.md` | Why it changed, what it means, what's still missing | Someone reading about *this* release specifically |
| This file | How a release gets cut | The maintainer, when cutting one |
