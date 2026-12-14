# Cops

All cops are in the `GitHubActions` department. They inspect workflows only, which are YAML files with a `jobs` mapping. Fifteen are enabled by default: the ones that prevent a security or correctness problem for any workflow. The others encode a house style, assume a project setup that not every repository has, or depend on data that ages, so they are opt in. To enable or disable cops and set their options, see [Configuration](configuration.md).

- Security and safety: `ExplicitPermissions`, `PinnedActions`, `ScriptInjection`, `DeprecatedCommands`, and `IfExpression`.
- Workflow structure: `UnknownKeys`, `UnknownEvents`, `InvalidPermissions`, `InvalidCron`, `StepKind`, `EmptyMatrix`, `JobNeeds`, and `DuplicateIds`.
- Robustness: `JobTimeout`, `Concurrency`, and `PreferCancelInProgress`.
- Style: `NameCapitalization`, `WorkflowFileName`, `MatrixEntry`, and `RequireRunStepShell`.
- Ruby projects: `RubyVersionQuoted`, `RubyBundlerCache`, and `RubyBundleExec`.
- Data driven, opt in: `RunnerLabels` and `OutdatedActions`.

## GitHubActions/ExplicitPermissions

Enabled by default. Requires `permissions` on the workflow, or on every job, so that the token is never implicitly broad. An offense is reported at the key of each job without permissions.

```yaml
# bad
jobs:
  test:
    runs-on: ubuntu-latest

# good
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
```

## GitHubActions/JobTimeout

Disabled by default, because a timeout on every job is a chore that not every project wants. Requires `timeout-minutes` on every job, so that a hung job does not run for six hours. Jobs that call a reusable workflow with `uses` are skipped, because GitHub does not allow a timeout on them.

```yaml
# bad
jobs:
  test:
    runs-on: ubuntu-latest

# good
jobs:
  test:
    runs-on: ubuntu-latest
    timeout-minutes: 15
```

## GitHubActions/Concurrency

Enabled by default. Requires a workflow-level `concurrency` group, so that superseded runs do not pile up. The offense is reported at the `jobs` key. A workflow that only other workflows call, with `workflow_call` as its only event, is skipped, because `github.workflow` in it is the caller's name, so its group could collide with the caller's own group.

```yaml
# bad
jobs:
  test:
    runs-on: ubuntu-latest

# good
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
jobs:
  test:
    runs-on: ubuntu-latest
```

## GitHubActions/NameCapitalization

Disabled by default. Checks that workflow, job, and step names use title case. Minor words from `MinorWords` stay lowercase unless they are the first or last word. Words with a capital letter inside, such as `macOS`, and words that start with a digit are accepted. Text inside `${{ }}` expressions is ignored. Words in `IgnoredWords` are accepted as written. Quote words that YAML reads as booleans, such as `'on'` and `'no'`.

```yaml
# bad
name: run the tests
steps:
  - name: Send coverage To coveralls

# good
name: Run the Tests
steps:
  - name: Send Coverage to Coveralls
```

```yaml
GitHubActions/NameCapitalization:
  Enabled: true
  IgnoredWords:
    - npm
```

## GitHubActions/WorkflowFileName

Disabled by default. Checks that the file is named after the workflow `name:`, in lowercase with dashes, keeping the `.yml` or `.yaml` extension. Workflows without a name, or with an expression in the name, are skipped.

```yaml
# bad: in .github/workflows/ci.yml
name: Lint Code

# good: in .github/workflows/lint-code.yml
name: Lint Code
```

## GitHubActions/MatrixEntry

Disabled by default. Requires a matrix with a single `entry` array of inline mappings, so every combination is explicit and readable on one line. `include`, `exclude`, and other axes are reported at their key, and an `entry` that is an expression, such as `fromJSON(...)`, is accepted.

```yaml
# bad
matrix:
  ruby: ['3.3', '4.0']
  include:
    - ruby: head

# good
matrix:
  entry:
    - { ruby: '3.3' }
    - { ruby: '4.0' }
    - { ruby: head }
```

## GitHubActions/PinnedActions

Enabled by default. Requires `uses` to point at a full 40-character commit SHA, so that a moved tag cannot change what runs. Local actions that start with `./` and `docker://` images are skipped. It does not use the network, and it does not check that the SHA matches the version in the comment. Use `AllowedActions`, a list of patterns that match `owner/repo`, for actions you trust.

```yaml
# bad
- uses: actions/checkout@v4

# good
- uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
```

```yaml
GitHubActions/PinnedActions:
  AllowedActions:
    - 'actions/*'
```

## GitHubActions/PreferCancelInProgress

Disabled by default. Requires every `concurrency` group, on the workflow or on a job, to set `cancel-in-progress`, so that the choice is visible. A group written as a plain string is reported too.

```yaml
# bad
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}

# good
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}
```

## GitHubActions/RequireRunStepShell

Disabled by default. Requires `run` steps to choose a shell, with `shell` on the step or `defaults.run.shell` on the job or the workflow, instead of the runner's default. The offense is reported at the `run` key.

```yaml
# bad
steps:
  - run: echo ok

# good
defaults:
  run:
    shell: bash
```

## GitHubActions/RubyVersionQuoted

Enabled by default. Requires Ruby versions to be quoted, because YAML reads an unquoted `3.10` as the number 3.1 and `4.0` as 4, which installs the wrong Ruby. It checks the values of the keys in `Keys`, `ruby` and `ruby-version` by default, wherever they appear, including matrix entries and lists. Versions such as `3.3.1` and `head` are already strings and are accepted. With the default `EnforcedStyle: float`, plain decimal numbers such as `3.3` are reported, and integers such as `4` are accepted. With `EnforcedStyle: all`, every plain number is reported, so that every version is quoted.

```yaml
# bad
- uses: ruby/setup-ruby@v1
  with:
    ruby-version: 3.10

# good
- uses: ruby/setup-ruby@v1
  with:
    ruby-version: '3.10'
```

## GitHubActions/RubyBundlerCache

Disabled by default. Requires `ruby/setup-ruby` steps to set `bundler-cache`, which installs gems and caches them, instead of a hand-written cache step or a separate `bundle install`. The offense is reported at the `uses` value, and `bundler-cache: false` is reported too.

```yaml
# bad
- uses: ruby/setup-ruby@v1

# good
- uses: ruby/setup-ruby@v1
  with:
    bundler-cache: true
```

## GitHubActions/RubyBundleExec

Disabled by default. Requires the commands in `Commands`, `rake`, `rspec`, and `rubocop` by default, to run through `bundle exec` in `run` steps, so that they use the gems from the lock file. A command is recognized at the start of a line or after `;`, `&`, `|`, or `(`. One offense is reported for each step, at the `run` value.

```yaml
# bad
- run: rake spec

# good
- run: bundle exec rake spec
```

## GitHubActions/DeprecatedCommands

Enabled by default. Reports the workflow commands that GitHub disabled, `::set-output`, `::save-state`, `::set-env`, and `::add-path`, in `run` scripts. The offense is reported at the command, and the message names the environment file to write to instead.

```yaml
# bad
- run: echo "::set-output name=version::1.2.3"

# good
- run: echo "version=1.2.3" >> "$GITHUB_OUTPUT"
```

## GitHubActions/ScriptInjection

Enabled by default. Reports `${{ }}` expressions in `run` scripts, and in the `script` of `actions/github-script`, that insert text an outsider controls, such as an issue or pull request title or body, a comment, a branch name, or a commit message. The text becomes part of the script, so it can run commands. The offense is reported at the whole expression. Pass the value through `env` instead, so the shell reads it as data.

```yaml
# bad
- run: echo "${{ github.event.pull_request.title }}"

# good
- run: echo "$TITLE"
  env:
    TITLE: ${{ github.event.pull_request.title }}
```

## GitHubActions/IfExpression

Enabled by default. Reports `if` conditions on jobs and steps that mix text with `${{ }}`. GitHub reads such a condition as a non-empty string, so it is always true. Either leave out the `${{ }}`, or put the whole condition inside it.

```yaml
# bad
- if: ${{ github.ref }} == 'refs/heads/main'

# good
- if: github.ref == 'refs/heads/main'
```

## GitHubActions/UnknownKeys

Enabled by default. Reports keys that GitHub does not know on the workflow, on jobs, on steps, and in `strategy`. GitHub ignores a misspelled key silently, so a typo such as `timeout-minute` leaves the setting off. The offense is reported at the key, with a suggestion when one is close. List keys that GitHub added after this cop was written in `AllowedKeys`.

```yaml
# bad
jobs:
  test:
    timeout-minute: 10

# good
jobs:
  test:
    timeout-minutes: 10
```

```yaml
GitHubActions/UnknownKeys:
  AllowedKeys:
    - snapshot-name
```

## GitHubActions/JobNeeds

Enabled by default. Reports a `needs` entry that names a job that does not exist, at the entry, and every job that needs itself through a cycle, at the job key.

```yaml
# bad
jobs:
  deploy:
    needs: tset
  test:
    needs: deploy
```

## GitHubActions/DuplicateIds

Enabled by default. Reports a job id that appears twice in `jobs`, and a step `id` that repeats within a job, at the second use. A repeated step id makes `steps.<id>` refer to only one of the steps.

```yaml
# bad
steps:
  - id: build
    run: make
  - id: build
    run: make test
```

## GitHubActions/InvalidPermissions

Enabled by default. Reports `permissions`, on the workflow or on a job, with a scope GitHub does not have, a value other than `read`, `write`, or `none`, or a text value other than `read-all` or `write-all`. A misspelled scope is ignored, so the token keeps the default access. Unknown scopes are reported at the key, and bad values at the value.

```yaml
# bad
permissions:
  content: read

# good
permissions:
  contents: read
```

## GitHubActions/UnknownEvents

Enabled by default. Reports events in `on` that GitHub does not have, whether `on` is a name, a list, or a mapping. The offense is reported at the event.

```yaml
# bad
on: [push, pull-request]

# good
on: [push, pull_request]
```

## GitHubActions/InvalidCron

Enabled by default. Reports `cron` values in `schedule` that are not five valid fields: minute, hour, day of the month, month, and day of the week. Lists, ranges, steps, and the month and weekday names are accepted. The message names the first invalid field.

```yaml
# bad
schedule:
  - cron: '60 0 * * *'

# good
schedule:
  - cron: '0 0 * * *'
```

## GitHubActions/StepKind

Enabled by default. Requires every step to have exactly one of `uses` and `run`. A step with neither is reported at its first key, and a step with both at `run`.

```yaml
# bad
steps:
  - name: Test

# good
steps:
  - name: Test
    run: bundle exec rake
```

## GitHubActions/EmptyMatrix

Enabled by default. Reports a `matrix` with no dimensions and no `include`, at the `matrix` key, and a dimension with no values, at the dimension key. GitHub fails a job whose matrix is empty.

```yaml
# bad
strategy:
  matrix:
    ruby: []

# good
strategy:
  matrix:
    ruby: ['3.3', '4.0']
```

## GitHubActions/RunnerLabels

Disabled by default, because many projects use their own runners. Reports `runs-on` labels that are not GitHub-hosted runners, such as a removed `ubuntu-20.04` or a typo. A label that reads `${{ matrix.os }}`, or `${{ matrix.entry.os }}`, stands for the values in the matrix, which are checked at their position. Jobs with `self-hosted`, runner groups, and other expressions are skipped. The `Labels` option holds the hosted runners from the [runner images list](https://github.com/actions/runner-images#available-images). Add labels of your own runners to `AdditionalLabels`.

```yaml
GitHubActions/RunnerLabels:
  Enabled: true
  AdditionalLabels:
    - big-runner
```

```yaml
# bad
runs-on: ubuntu-20.04

# good
runs-on: ubuntu-latest
```

## GitHubActions/OutdatedActions

Disabled by default, because the versions it knows age. Reports actions used at an older major version than `MinimumVersions` lists, at the `uses` value. The version comes from the tag, or from the `# v1.2.3` comment after a commit SHA, so it works with `PinnedActions`. A reference without a version, such as `@main`, is skipped. `MinimumVersions` maps an action to its minimum major version, and the defaults are the latest majors of common actions. Add your own, or lower one to accept older versions.

```yaml
GitHubActions/OutdatedActions:
  Enabled: true
  MinimumVersions:
    actions/checkout: 6
```

```yaml
# bad
- uses: actions/checkout@v4

# good
- uses: actions/checkout@v7
```
