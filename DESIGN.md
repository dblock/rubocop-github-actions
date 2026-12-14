# Design

`rubocop-github-actions` is a RuboCop plugin that checks the policy and style of GitHub Actions workflows. It does not check correctness: expressions, action inputs, `needs:` references, and shell scripts stay with actionlint and jactionlint.

## Status

Implemented: the plugin and workflow loading, and the twenty-five cops described in [docs/cops.md](docs/cops.md): `ExplicitPermissions`, `JobTimeout`, `Concurrency`, `PinnedActions`, `RubyVersionQuoted`, `DeprecatedCommands`, `ScriptInjection`, `IfExpression`, `UnknownKeys`, `JobNeeds`, `DuplicateIds`, `InvalidPermissions`, `UnknownEvents`, `InvalidCron`, `StepKind`, and `EmptyMatrix` are enabled by default, and the others are opt in. They are `NameCapitalization`, `WorkflowFileName`, `MatrixEntry`, `PreferCancelInProgress`, `RequireRunStepShell`, `RubyBundlerCache`, `RubyBundleExec`, `RunnerLabels`, and `OutdatedActions`.

## Cop Conventions

All cops live in a flat `GitHubActions` department, as `GitHubActions/<Name>`, and report offenses on the exact YAML key or value. There is no autocorrection, because each rule needs a human decision. A cop is enabled by default only if it prevents a security or correctness problem in any workflow, such as a moved tag or a Ruby version that YAML turns into a number. Cops that encode a house style, or that assume a project setup, are disabled: `RubyBundlerCache` fails without a Gemfile, and `RubyBundleExec` flags tools installed outside the bundle. Cop options are documented next to each cop, and word lists use quoted strings, because YAML reads `on` and `no` as booleans.

## Later Candidates

A gemspec cross-check of the Ruby matrix, end-of-life Ruby versions from a configurable list, trusted-publishing checks for release workflows, and Dependabot ecosystem checks.

## Parsing

Cops parse workflows with `Psych.parse_stream`, which keeps line and column positions and ships with Ruby. The `Document` class wraps the parsed nodes and maps them to ranges in the original source buffer, in characters, so offenses point at the real position after non-ASCII text. A file that is not valid YAML, or that has no `jobs` mapping, produces no offenses: syntax belongs to other tools.

The plugin does not depend on `rubocop-yaml`. It does not patch `ProcessedSource.from_file` for every YAML file, so it cannot clash with other YAML plugins.

## Host Integration

The plugin follows the structure of `rubocop-prose`. A `lint_roller` plugin registers the cops and `config/default.yml`. Three small patches make RuboCop read workflows, and each applies only to files that match `GitHubActions/Include`, which defaults to `**/.github/workflows/*.yml` and `*.yaml`:

- `TargetFinder` also discovers matching files, which RuboCop skips because they are hidden and not Ruby.
- `Runner#get_processed_source` builds a `ProcessedSource` for them with `github_actions: true`.
- `ProcessedSource` keeps the YAML text as the buffer, with an empty Ruby syntax tree. It reports `valid_syntax?` as false, so RuboCop runs only the cops that opt in through `on_other_file`, and none of the Ruby cops. It also supplies comments that hold `rubocop:` directives, and line tokens, so that RuboCop can tell a directive on its own line from one after code. As a result, `# rubocop:disable` and `# rubocop:enable` work in YAML. A `#` inside a quoted string is not a comment, and directives are matched only after whitespace.

## Benchmarks

Benchmarks use `benchmark-ips`, not hand-rolled timers. `benchmark/corpus.rb` generates workflows from a seed, with a known mix of offenses. `benchmark/run.rb` measures parsing and all cops separately at several sizes, and a full in-process RuboCop run with and without workflows, so plugin startup cost shows up on its own. Every phase checks its offense count before timing, so a broken change cannot look fast. The quick profile runs only on demand in the `Benchmarks` workflow, and it asserts no thresholds.

Every cop reads the same document, so `Document#entries` builds the entries of each mapping once and shares them. Profiling found no single hot cop: the time was spread across the cops, each repeating the same scans. Caching the jobs and steps lists as well gave no measurable gain, so it was left out.

## Artwork

The logo pairs the RuboCop helmet with a gear that holds a play button, the symbol of a workflow, in the way rubocop-prose pairs the helmet with a scroll. It keeps both silhouettes legible at the README's 107 pixel display size, and its opaque white background keeps contrast on dark pages.

`assets/rubocop-logo.svg` is copied unchanged from [the official website's SVG at a pinned commit](https://github.com/rubocop/rubocop.org/blob/e48d295d87264ea7dbfa0c6df7c7c4b56670979d/src/images/favicon.svg), and the upstream MIT copyright and permission notice is in [assets/RUBOCOP-LICENSE](assets/RUBOCOP-LICENSE). The gear and the play button are drawn for this project, are not GitHub's logo, and use this repository's [MIT license](LICENSE.txt). `tasks/logo.rb` generates `assets/logo.svg` from the helmet file and renders `assets/logo.png`, so all artwork sources, rendered images, and the notice are packaged together.
