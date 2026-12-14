<img src="assets/logo.png" alt="The RuboCop helmet beside a gear with a play button" width="107">

# RuboCop GitHub Actions

[![Test](https://github.com/dblock/rubocop-github-actions/actions/workflows/test.yml/badge.svg)](https://github.com/dblock/rubocop-github-actions/actions/workflows/test.yml) [![Lint](https://github.com/dblock/rubocop-github-actions/actions/workflows/lint.yml/badge.svg)](https://github.com/dblock/rubocop-github-actions/actions/workflows/lint.yml) [![Package](https://github.com/dblock/rubocop-github-actions/actions/workflows/package.yml/badge.svg)](https://github.com/dblock/rubocop-github-actions/actions/workflows/package.yml) [![Coverage Status](https://coveralls.io/repos/github/dblock/rubocop-github-actions/badge.svg?branch=master)](https://coveralls.io/github/dblock/rubocop-github-actions?branch=master)

RuboCop cops for the policy and style of GitHub Actions workflows, including recommendations for Ruby projects. It complements correctness linters such as [actionlint](https://github.com/rhysd/actionlint) and [jactionlint](https://github.com/jdx/jactionlint), which check expressions, action inputs, and scripts.

## Installation

The gem is not published yet. Once it is, add it to the `Gemfile`:

```ruby
gem 'rubocop-github-actions', require: false
```

## Usage

Enable the plugin in `.rubocop.yml`:

```yaml
plugins:
  - rubocop-github-actions
```

Run `bundle exec rubocop`. RuboCop now also inspects `.github/workflows/*.yml` and `.github/workflows/*.yaml`, and reports offenses at the exact line and column:

```text
.github/workflows/test.yml:8:3: C: GitHubActions/JobTimeout: Set `timeout-minutes` on this job.
```

Disable a cop for one place with a comment, as in Ruby: `test: # rubocop:disable GitHubActions/JobTimeout`.

## Configuration

Sixteen cops are enabled by default: `ExplicitPermissions`, `JobTimeout`, `Concurrency`, `PinnedActions`, `RubyVersionQuoted`, `DeprecatedCommands`, `ScriptInjection`, `IfExpression`, `UnknownKeys`, `JobNeeds`, `DuplicateIds`, `InvalidPermissions`, `UnknownEvents`, `InvalidCron`, `StepKind`, and `EmptyMatrix`. Enable the others one by one, and disable a default one the same way:

```yaml
GitHubActions/MatrixEntry:
  Enabled: true

GitHubActions/PinnedActions:
  Enabled: false
```

Change the files that are inspected with the `GitHubActions` department, and exclude files from one cop with its `Exclude`:

```yaml
GitHubActions:
  Include:
    - '.github/workflows/*.yml'
    - 'ci/*.yml'

GitHubActions/JobTimeout:
  Exclude:
    - '.github/workflows/release.yml'
```

## Documentation

- [Cops](docs/cops.md) describes each cop with examples.
- [DESIGN.md](DESIGN.md) describes the design and the planned cops.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), [DESIGN.md](DESIGN.md), [RELEASING.md](RELEASING.md), [SECURITY.md](SECURITY.md), and the [changelog](CHANGELOG.md).

## License

See [LICENSE.txt](LICENSE.txt).
