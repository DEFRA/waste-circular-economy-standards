# Developer setup

How to set up your machine to work on this repository. The working process (branches,
PRs, ADRs) is in the [README](../README.md).

## Make targets

Common tasks are wrapped in the [Makefile](../Makefile); run `make help` to list them. Prefer
these over running the underlying tools by hand so everyone, and CI, does the same thing.

| Command                        | What it does                                                        |
|--------------------------------|---------------------------------------------------------------------|
| `make new TITLE="Use mermaid"` | Creates branch `adr/NNNN-use-mermaid`, the ADR from the template, and its index row |
| `make approve ADR=0003`        | Sets a `Proposed` ADR to `Accepted` in the file and the index. Refuses anything else, including `Rejected` |
| `make tools`                   | Checks the tools you need are installed and shows how to install any that are missing |
| `make lint`                    | shellcheck, shfmt and [rumdl](https://github.com/rvben/rumdl) (Markdown) |
| `make test`                    | Runs the script tests                                               |

Run `make lint test` before opening a PR; CI runs the same targets.

## Tools to install locally

The tools you need are listed in [tools.yaml](../scripts/tools.yaml), along with a one-line
purpose and install commands for each. Check what you have, and what to run for anything
missing:

```shell
# report installed and missing tools, with install hints for the missing ones
make tools
```

`make tools` only reports; it never installs anything. It exits non-zero if a tool is
missing, so it is safe to use in scripts. The list covers git, make, yq, bats, shellcheck,
shfmt, [rumdl](https://github.com/rvben/rumdl) and the GitHub CLI. Install from a package
manager or a prebuilt release; there is no need to build any of them from source.

The rumdl version is pinned in `scripts/tools.yaml` and in the CI workflow. Change both
together when upgrading. To add a tool, add an entry to `scripts/tools.yaml` (a name,
purpose, command and install hints), and add it to the CI install step if CI needs it.

## Changing GitHub Actions

Workflows keep readable tags such as `actions/checkout@v4`. The commit each tag resolves
to is recorded in `.github/workflows/actions.lock`, so action changes show up in PR diffs.
Install the extension once, then re-run it whenever you add or change a workflow, and
commit the updated lockfile:

```shell
# one-off install of the lockfile extension
gh extension install github/gh-actions-lock
# pin every action under .github/workflows and update actions.lock
gh actions-lock
# read-only check that the lockfile is current
gh actions-lock --no-fix
```

Do not edit `actions.lock` by hand.
