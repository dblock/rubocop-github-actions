# Working on RuboCop GitHub Actions

Read [CONTRIBUTING.md](CONTRIBUTING.md) for setup, validation, and pull request conventions, and [DESIGN.md](DESIGN.md) before changing file loading, parsing, or cop behavior.

## Purpose and Non-Goals

This gem is a RuboCop plugin with policy and style cops for GitHub Actions workflows, plus Ruby-specific recommendations. It is not a port of actionlint. It covers the checks that need only the YAML tree of one file. Do not add expression or type checking, action input validation, shell script checks, or network lookups, which stay with actionlint and jactionlint.

## Code and Tests

- Cops go in `lib/rubocop/cop/github_actions/`, and plugin and parsing code in `lib/rubocop/github_actions/`.
- Specs and fixture workflows go in `spec/`, and default cop configuration in `config/`.
- User documentation goes in README and `docs/`: README stays short, `docs/cops.md` documents each cop, and `docs/configuration.md` documents configuration. Keep `DESIGN.md` to the design and its rationale.
- Runtime dependencies are `rubocop` and `lint_roller`. Parse YAML with `Psych` directly, and do not depend on `rubocop-yaml`.
- Benchmarks live in `benchmark/` and run with `bundle exec rake bench` and `bundle exec rake bench:quick`. Keep them working, and report measured before and after numbers for every performance change.

## Invariants

- Cops read only the file under inspection, never other files or the network, and never change global state or other plugins' behavior.
- Offenses point at the exact line and column of the offending YAML key or value, using original source offsets.
- Source loading applies only to files that match the `GitHubActions` `Include` patterns.
- A cop is enabled by default only if it prevents a security or correctness problem in any workflow. House style cops, cops that assume a project setup, and cops that depend on data that ages are disabled by default. `spec/default_config_spec.rb` pins the enabled set.
- Every cop has an entry in `config/default.yml` and a section in `docs/cops.md`, and `spec/default_config_spec.rb` checks both.
- Do not add autocorrection unless the rewrite is always safe.
- Do not add a dependency for something Psych or RuboCop already provides.
- Keep `assets/rubocop-logo.svg` and its license notice unchanged, and regenerate `assets/logo.svg` and `assets/logo.png` with `bundle exec rake logo`, not by hand.

## Validation

Run `bundle exec rake` (specs and RuboCop) and `bundle exec rake build` before every commit and push. Danger runs only in pull request CI. Report checks that cannot run instead of pushing unverified changes.

## Workflow and Policies

- Name branches `<username>/<topic>` and start work on a topic branch in the existing checkout. Use a sibling worktree, created with `git twig new`, only for parallel work.
- Stack small pull requests, and register them with `gh stack link`. Merge only with rebase merges, and never merge without an explicit request.
- Keep one coherent commit per pull request, and update it with a guarded `--force-with-lease`. Never rewrite another contributor's work, and never force-push `master`.
- Add the `Co-Authored-By: Claude <noreply@anthropic.com>` trailer to AI-assisted commits. Disclose in AI-authored pull request descriptions and comments that the author is an AI acting on behalf of `@dblock`. Do not include session links.
- Verify current releases of dependencies and GitHub Actions instead of copying versions. Pin actions to commit SHAs with a version comment.
- CI uses separate `test.yml`, `lint.yml`, and `package.yml` workflows with one `matrix.entry` array of inline mappings, least-privilege permissions, and Coveralls reporting.
- Add changelog entries for features, improvements, and fixes, and keep documentation current with behavior.
- Publishing, tags, releases, the `release` environment, and trusted-publisher setup each need explicit authorization. Never commit secrets, and never dispatch `release.yml` without authorization, even as a dry run. See [RELEASING.md](RELEASING.md).
- Releases use `ruby-gem-release` and a manually dispatched `release.yml` that pushes release commits and tags directly to `master`. The `master` ruleset blocks force pushes and deletion with no bypass actors and has no pull request requirement, so every writer can push directly. Ordinary development still goes through pull requests.
- Keep the local `release` Rake tasks disabled in the Rakefile, so nobody can publish around the workflow.
