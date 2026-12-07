[![StepSecurity Maintained Action](https://raw.githubusercontent.com/step-security/maintained-actions-assets/main/assets/maintained-action-banner.png)](https://docs.stepsecurity.io/actions/stepsecurity-maintained-actions)

# action-pylint

[![Test](https://github.com/step-security/action-pylint/workflows/Test/badge.svg)](https://github.com/step-security/action-pylint/actions?query=workflow%3ATest)
[![reviewdog](https://github.com/step-security/action-pylint/workflows/reviewdog/badge.svg)](https://github.com/step-security/action-pylint/actions?query=workflow%3Areviewdog)
[![GitHub release (latest SemVer)](https://img.shields.io/github/v/release/step-security/action-pylint?logo=github&sort=semver)](https://github.com/step-security/action-pylint/releases)


This repo contains a action to run [pylint](https://pypi.org/project/pylint).

> [!WARNING]
> If `pylint` is not already installed on the runner, this action installs the latest release from PyPI (`pip install --upgrade pylint`) without a version pin or hash verification. To avoid this, install a pinned version of pylint in an earlier step of your workflow (for example `pip install pylint==<version>`), so the action uses it instead.

## Input

```yaml
inputs:
  github_token:
    description: "GITHUB_TOKEN"
    required: true
    default: "${{ github.token }}"
  workdir:
    description: "Working directory relative to the root directory."
    required: false
    default: "."
  glob_pattern:
    description: "Glob pattern of the files to lint"
    required: false
    default: "."
  pylint_rc:
    description: "Path to the .pylintrc configuration file. pylint automatically searches for it if not provided."
    required: false
    default: ""
  pylint_args:
    description: "Args provided to pylint."
    required: false
    default: ""
  ### Flags for reviewdog ###
  tool_name:
    description: "Tool name to use for reviewdog reporter."
    required: false
    default: "pylint"
  level:
    description: "Report level for reviewdog [info,warning,error]"
    required: false
    default: "error"
  reporter:
    description: "Reporter of reviewdog command [github-pr-check,github-pr-review]."
    required: false
    default: "github-pr-check"
  filter_mode:
    description: |
      Filtering mode for the reviewdog command [added,diff_context,file,nofilter].
      Default is added.
    required: false
    default: "added"
  fail_on_error:
    description: |
      Exit code for reviewdog when errors are found [true,false]
      Default is `false`.
    required: false
    default: "false"
  reviewdog_flags:
    description: "Additional reviewdog flags"
    required: false
    default: ""
```

## Usage

```yaml
name: reviewdog
on: [pull_request]
jobs:
  pylint:
    name: runner / pylint
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: step-security/action-pylint@v0
        with:
          github_token: ${{ secrets.github_token }}
          # Change reviewdog reporter if you need [github-pr-check,github-check,github-pr-review].
          reporter: github-pr-review
          # Change reporter level if you need.
          # GitHub Status Check won't become failure with warning.
          level: warning
          glob_pattern: "**/*.py"
```

### Lint - reviewdog integration

This reviewdog action template itself is integrated with reviewdog to run lints
which is useful for Docker container based actions.

![reviewdog integration](https://user-images.githubusercontent.com/3797062/72735107-7fbb9600-3bde-11ea-8087-12af76e7ee6f.png)

Supported linters:

- [step-security/action-shellcheck](https://github.com/step-security/action-shellcheck)
- [step-security/action-hadolint](https://github.com/step-security/action-hadolint)
- [step-security/action-misspell](https://github.com/step-security/action-misspell)

