# Design

`rubocop-github-actions` is a RuboCop plugin that checks the policy and style of GitHub Actions workflows. It does not check correctness: expressions, action inputs, `needs:` references, and shell scripts stay with actionlint and jactionlint.

## Status

Only the gem skeleton exists. Everything below describes the agreed design, not implemented behavior.

## Planned Cops

All cops live in the `GitHubActions` department and report offenses on the exact YAML key or value. The first version has no autocorrection, because each rule needs a human decision.

Enabled by default:

- `Security/ExplicitPermissions` requires `permissions:` on the workflow or on every job.
- `Lint/JobTimeout` requires `timeout-minutes` on every job.
- `Style/Concurrency` requires a `concurrency` group on the workflow.

Disabled by default, because they encode a house style:

- `Style/NameCapitalization` checks that workflow, job, and step names use title case, with a configurable list of words to keep as written.
- `Naming/WorkflowFileName` checks that the file name matches the workflow `name:`.
- `Style/MatrixEntry` requires a single `entry` array of inline mappings, with no `include`, `exclude`, or extra axes.
- `Security/PinnedActions` requires `uses:` to be pinned to a commit SHA, without network access.
- `Style/PreferCancelInProgress` checks that `cancel-in-progress` is set for concurrency groups.
- `Style/RequireRunStepShell` checks that `run:` steps set a shell.

Ruby recommendations, in the `GitHubActions/Ruby` namespace and disabled by default:

- `Ruby/QuotedRubyVersion` requires `ruby-version` values to be strings, because an unquoted `3.10` is a YAML float that becomes `3.1`.
- `Ruby/BundlerCache` requires `bundler-cache: true` on `ruby/setup-ruby` instead of a hand-written cache or install step.
- `Ruby/BundleExec` requires `bundle exec` for `rspec`, `rubocop`, and `rake` in `run:` steps.

Later candidates are a gemspec cross-check of the Ruby matrix, end-of-life Ruby versions from a configurable list, trusted-publishing checks for release workflows, and Dependabot ecosystem checks.

## Parsing

Cops parse workflows with `Psych.parse_stream`, which keeps line and column positions and ships with Ruby. The plugin does not depend on `rubocop-yaml` and does not patch anything for other YAML plugins: its source loading applies only to files that match the department's `Include` patterns.

## Host Integration

The plugin follows the structure of `rubocop-prose`: a `lint_roller` plugin that registers the cops and their default configuration, and a small adapter that lets RuboCop inspect the workflow files that match `GitHubActions/Include`. The default patterns are `.github/workflows/*.yml`, `.github/workflows/*.yaml`, and composite `action.yml` files. The adapter keeps the original file source and byte offsets, so offenses point at the real position in the file.

How RuboCop loads a non-Ruby file into a `ProcessedSource` is established in a prototype before the cops are written, and this document is updated with the result.
