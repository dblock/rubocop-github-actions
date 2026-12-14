<img src="assets/logo.png" alt="The RuboCop helmet beside a gear with a play button" width="107">

# RuboCop GitHub Actions

[![Test](https://github.com/dblock/rubocop-github-actions/actions/workflows/test.yml/badge.svg)](https://github.com/dblock/rubocop-github-actions/actions/workflows/test.yml) [![Lint](https://github.com/dblock/rubocop-github-actions/actions/workflows/lint.yml/badge.svg)](https://github.com/dblock/rubocop-github-actions/actions/workflows/lint.yml) [![Package](https://github.com/dblock/rubocop-github-actions/actions/workflows/package.yml/badge.svg)](https://github.com/dblock/rubocop-github-actions/actions/workflows/package.yml) [![Coverage Status](https://coveralls.io/repos/github/dblock/rubocop-github-actions/badge.svg?branch=master)](https://coveralls.io/github/dblock/rubocop-github-actions?branch=master)

RuboCop cops that lint GitHub Actions workflows, with the same offense output, `.rubocop.yml` configuration, and `# rubocop:disable` comments you already use for Ruby. It catches workflow mistakes that GitHub ignores silently, such as a misspelled `timeout-minute` key, and security problems such as pasting an issue title into a shell script. Ruby projects also get cops for their setup and test workflows.

It covers the checks that need only the workflow file. It complements [actionlint](https://github.com/rhysd/actionlint) and [jactionlint](https://github.com/jdx/jactionlint), which check expression types, shell scripts, and action inputs.

## Installation

Requires Ruby 3.3 or later and RuboCop 1.72.1 or later, before 2.0. Add the gem to the `Gemfile` and run `bundle install`:

```ruby
gem 'rubocop-github-actions', require: false
```

## Usage

Enable the plugin in `.rubocop.yml`:

```yaml
plugins:
  - rubocop-github-actions
```

Then run `bundle exec rubocop`. RuboCop now also inspects `.github/workflows/*.yml` and `.github/workflows/*.yaml`, and reports offenses at the exact line and column of the key or value:

```text
.github/workflows/test.yml:3:1: C: GitHubActions/Concurrency: Set a concurrency group on the workflow.
```

Fifteen cops are enabled by default, the ones that prevent a security or correctness problem in any workflow. Disable one for a single place with a comment, as in Ruby:

```yaml
jobs:
  test: # rubocop:disable GitHubActions/ExplicitPermissions
```

## Documentation

- [Cops](docs/cops.md) describes each cop with examples, and says which are enabled by default.
- [Configuration](docs/configuration.md) explains how to enable and disable cops, set cop options, and choose which files are inspected.
- [DESIGN.md](DESIGN.md) describes how the plugin loads and parses workflows.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), [DESIGN.md](DESIGN.md), [RELEASING.md](RELEASING.md), [SECURITY.md](SECURITY.md), and the [changelog](CHANGELOG.md).

## License

See [LICENSE.txt](LICENSE.txt).
