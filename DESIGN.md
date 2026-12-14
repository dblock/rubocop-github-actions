# Design

`rubocop-github-actions` is a RuboCop plugin that checks the policy and style of GitHub Actions workflows. It does not check correctness: expressions, action inputs, `needs:` references, and shell scripts stay with actionlint and jactionlint.

## Status

Implemented: the plugin and workflow loading, and three cops, `ExplicitPermissions`, `JobTimeout`, and `Concurrency`, which are described in [docs/cops.md](docs/cops.md). The cops below under Planned Cops are agreed but not implemented.

## Planned Cops

All cops live in a flat `GitHubActions` department, as `GitHubActions/<Name>`, and report offenses on the exact YAML key or value. The first version has no autocorrection, because each rule needs a human decision. The three cops above are enabled by default.

Planned, and disabled by default because they encode a house style:

- `NameCapitalization` checks that workflow, job, and step names use title case, with a configurable list of words to keep as written.
- `WorkflowFileName` checks that the file name matches the workflow `name:`.
- `MatrixEntry` requires a single `entry` array of inline mappings, with no `include`, `exclude`, or extra axes.
- `PinnedActions` requires `uses:` to be pinned to a commit SHA, without network access.
- `PreferCancelInProgress` checks that `cancel-in-progress` is set for concurrency groups.
- `RequireRunStepShell` checks that `run:` steps set a shell.

Ruby recommendations, disabled by default:

- `RubyVersionQuoted` requires `ruby-version` values to be strings, because an unquoted `3.10` is a YAML float that becomes `3.1`.
- `RubyBundlerCache` requires `bundler-cache: true` on `ruby/setup-ruby` instead of a hand-written cache or install step.
- `RubyBundleExec` requires `bundle exec` for `rspec`, `rubocop`, and `rake` in `run:` steps.

Later candidates are a gemspec cross-check of the Ruby matrix, end-of-life Ruby versions from a configurable list, trusted-publishing checks for release workflows, and Dependabot ecosystem checks.

## Parsing

Cops parse workflows with `Psych.parse_stream`, which keeps line and column positions and ships with Ruby. The `Document` class wraps the parsed nodes and maps them to ranges in the original source buffer, in characters, so offenses point at the real position after non-ASCII text. A file that is not valid YAML, or that has no `jobs` mapping, produces no offenses: syntax belongs to other tools.

The plugin does not depend on `rubocop-yaml`. It does not patch `ProcessedSource.from_file` for every YAML file, so it cannot clash with other YAML plugins.

## Host Integration

The plugin follows the structure of `rubocop-prose`. A `lint_roller` plugin registers the cops and `config/default.yml`. Three small patches make RuboCop read workflows, and each applies only to files that match `GitHubActions/Include`, which defaults to `**/.github/workflows/*.yml` and `*.yaml`:

- `TargetFinder` also discovers matching files, which RuboCop skips because they are hidden and not Ruby.
- `Runner#get_processed_source` builds a `ProcessedSource` for them with `github_actions: true`.
- `ProcessedSource` keeps the YAML text as the buffer, with an empty Ruby syntax tree. It reports `valid_syntax?` as false, so RuboCop runs only the cops that opt in through `on_other_file`, and none of the Ruby cops. It also supplies comments that hold `rubocop:` directives, and line tokens, so that RuboCop can tell a directive on its own line from one after code. As a result, `# rubocop:disable` and `# rubocop:enable` work in YAML. A `#` inside a quoted string is not a comment, and directives are matched only after whitespace.
