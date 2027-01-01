# Agent Guidelines

This repository provides `gsyncmap` — a generic, type-safe wrapper around [`sync.Map`](https://pkg.go.dev/sync#Map) for Go.

## Repository Structure

| File | Description |
|------|-------------|
| `map.go` | `Map[Key, Value]` — generic concurrent map, value type can be `any` |
| `comparable_map.go` | `ComparableMap[Key, Value]` — variant requiring `comparable` value type |
| `map_test.go` | Unit tests |
| `map_example_test.go` | Runnable example tests (shown in pkg.go.dev) |
| `README.md` / `README.zh-TW.md` | User documentation in English / Traditional Chinese |

## Development Commands

```sh
# Run tests (with race detector)
make test
# go test -race -failfast ./...

# Run tests with the minimum Go version, read from go.mod
make test-min-go

# Run tests with coverage and print a per-function summary
make cover
# go test -race -covermode=atomic -coverprofile=coverage.out ./...
# go tool cover -func=coverage.out

# Same as cover, then write coverage.html
make cover-html
# go tool cover -html=coverage.out -o coverage.html

# Run linter (verifies config, then lints)
make lint
# golangci-lint config verify
# golangci-lint run --new-from-rev=HEAD ./...

# Run linter with auto-fix
make fix
# go mod tidy
# golangci-lint run --new-from-rev=HEAD --fix ./...

# Check that go.mod/go.sum are tidy
make check-tidy
# go mod tidy -diff

# Run every prek hook over all files (gitleaks, check-tidy, lint, test and test-min-go included)
make check
# prek run --all-files --show-diff-on-failure
```

> **Note:** `lint`/`fix` use `--new-from-rev=$(NEW_FROM_REV)` (default `HEAD`), and
> `.golangci.yaml` sets `whole-files: true`, so they cover every line of each changed file,
> not only the changed lines. To lint the whole tree, pass an empty revision, e.g.
> `make lint NEW_FROM_REV=`.

Tool versions are pinned in `mise.toml` (see it for the exact Go, golangci-lint, gitleaks
and prek versions). The linter uses the golangci-lint v2 config schema (`.golangci.yaml`,
`version: "2"`).

`mise.lock` holds the checksums. To upgrade a tool, change its version in `mise.toml`, run
`mise lock`, and commit both files; CI installs with `--locked` and fails if they disagree.
Dependabot does not cover mise, so these upgrades are manual.

`min_version` in `mise.toml` is the oldest mise release that reads the format of `mise.lock`;
older releases install tools without checking the checksums. Raise it when
`mise lock --upgrade` moves the file to a newer format.

## CI

GitHub Actions workflows:

- `.github/workflows/check.yml`: `make check` on pull requests and `main` (the `main` run
  fills the Go cache that pull requests read)
- `.github/workflows/coverage.yml`: `make cover` and Codecov upload on pull requests, `main`
  and `v*` tags (needs the `CODECOV_TOKEN` secret)
- `.github/workflows/codeql.yml`: CodeQL analysis for Go and the workflow files
- `.github/workflows/verify-lockfile.yml`: `actions.lock` verification on pull requests and
  `main`

After changing any `uses:`, or adding or renaming a workflow, run `gh actions-lock` and commit
`.github/workflows/actions.lock`; never edit that file by hand. It needs `gh auth login`. The
dev container installs it; elsewhere, run `gh extension install github/gh-actions-lock` once.

Dependabot (`.github/dependabot.yml`) opens monthly pull requests for action updates: one for
all minor and patch updates, and one for each major update. Each also updates `actions.lock`.

Install the tools that hooks need with mise, so that CI caches them. CI does not cache remote
hook repositories.

Before opening or updating a PR, run `make check NEW_FROM_REV=origin/main`, the same check as
CI: the git hooks lint only the files changed in each commit, while CI lints every file
changed in the PR.

## Git Hooks

[prek](https://prek.j178.dev/) runs the hooks in `prek.toml`, including `lint`, `test` and
`test-min-go`, on every commit. `make check` runs them over all files.

- Install them with `prek install --allow-missing-config` (the devcontainer does this);
  prefix it with `mise exec --` if mise is not activated in your shell.
- Commits also need `go`, `golangci-lint` and `gitleaks` on `PATH`, from mise or your own
  install. Your own prek must be 0.3.2 or newer: older versions do not read `prek.toml`, so
  the git hook passes without checking anything.
- A hook must never call `make check`, because that runs prek again.
- Do not edit files until a commit finishes: prek takes unstaged edits out of the working
  tree while the hooks run, and an edit saved in that time can be lost for good. If a
  commit was killed and unstaged edits are missing, restore them with
  `git apply ~/.cache/prek/patches/<file>.patch`.

## Code Conventions

- **Go version**: see the `go` directive in `go.mod` (toolchain pinned in `mise.toml`); module path `github.com/min0625/gsyncmap`
- All exported types and methods must have doc comments.
- `Map` is a defined type over `sync.Map` (`type Map[Key comparable, Value any] sync.Map`), accessed through the unexported `syncMap()` helper; do not add fields. The unexported `zero[T]()` helper returns the zero `Value` on miss. Convert values read from `sync.Map` with the unexported `cast[T]()` helper, never a bare `x.(T)`, which panics on a stored nil interface.
- `ComparableMap[Key, Value comparable]` embeds `Map` and only overrides `CompareAndDelete` / `CompareAndSwap` with non-deprecated implementations; all other methods are inherited. They can still panic when `Key` or `Value` is, or contains, an interface, so do not document them as panic-free.
- `CompareAndDelete` / `CompareAndSwap` on `Map` are intentionally **deprecated** — do not un-deprecate them. Direct users to `ComparableMap` instead.
- Keep the two types in sync: any new method added to `Map` should be considered for `ComparableMap` (and vice versa) when applicable.
- Keep `README.md` and `README.zh-TW.md` in sync: any change to one must be made to the other.
- New example functions must follow `Example*` naming conventions and include expected output comments so they serve as testable examples.

## Testing Guidelines

- All tests must pass with `-race` flag enabled.
- Cover both the normal (value found) and zero-value (key absent) code paths for every method.
- Do not add external test dependencies; use only the standard library.
