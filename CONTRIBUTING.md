# Contributing

## Setup and Validation

Use Ruby 3.3 or newer and RuboCop 1.72.1 or newer within 1.x.

```sh
bundle install
bundle exec rake
bundle exec rake build
```

- The default Rake task runs the specs and RuboCop. For focused changes, use `bundle exec rspec spec/path_to_spec.rb` and `bundle exec rubocop`.
- Lint covers Ruby, Markdown prose, embedded Ruby, and spelling. Add reviewed words to `.spellcheck.txt` instead of disabling the spelling cop.
- Specs write line and branch coverage to `coverage/`, and `coverage/lcov.info` is sent to [Coveralls](https://coveralls.io/github/dblock/rubocop-github-actions) from the Ruby 4.0 job. Inspect the report for uncovered runtime code, add behavior tests for it, and report remaining gaps with reasons instead of enforcing a threshold.
- CI runs in separate `Test`, `Lint`, and `Package` workflows on Ruby 3.3 and 4.0, plus Danger on pull requests. Danger runs only in pull request CI, not locally, so check its result on the pull request.

## Tests

- Keep specs in `spec/` next to the code they cover, with fixture workflows under `spec/fixtures/`.
- Cover offenses, clean files, exact line and column positions, configuration options, and error cases.
- Exercise the real RuboCop CLI in a subprocess when changing plugin loading or file selection.
- Use `example.com` addresses in fixtures.
- A new cop needs a spec, an entry in `config/default.yml`, a section in `docs/cops.md`, and a changelog entry.

## Benchmarks

- Run `bundle exec rake bench` for the full profile, or `bundle exec rake bench:quick` for a short one.
- Both build deterministic workflows from a seed in a temporary directory, check the offense counts before timing, and print a table of the parse phase, all cops, and two end-to-end RuboCop runs.
- To compare a change, run the same command on the base and on the change on an idle machine, alternate several times, and compare medians.
- The `Benchmarks` workflow runs the quick profile on demand and posts the table to the job summary. It asserts nothing, because runners vary.

## Artwork

Do not edit `assets/logo.svg` by hand, and leave the upstream `assets/rubocop-logo.svg` unchanged, with the notice in `assets/RUBOCOP-LICENSE`. Change the composition in `tasks/logo.rb`. With `rsvg-convert` installed, regenerate the SVG and the 512 pixel PNG from the repository root:

```sh
bundle exec rake logo
```

Check the full-size PNG and the README rendering at 107 pixels for clipping and legibility. The composition and attribution are in [DESIGN.md](DESIGN.md#artwork).

## Pull Requests

- Branch from the intended base as `<username>/<topic>`, and use a worktree only for work that runs in parallel with other work in the same checkout.
- Split larger work into small, focused pull requests, and stack them: each branches from and targets the one below it. Register the stack with `gh stack link`.
- Keep each pull request to one coherent commit relative to its base. Amend and push with `--force-with-lease=refs/heads/<branch>:<recorded-sha>` after fetching, and never force-push `master`.
- Merge with rebase merges only. Squash merges and merge commits are not used.
- Update the README, DESIGN, and other affected documents with the behavior. Keep each Markdown paragraph on one source line and use title case for headings.
- Add a changelog entry for features, improvements, and fixes, using the actual pull request number, and keep `- Your contribution here.` last.
- After a pull request merges, fetch with pruning and delete its local branch and any worktree.

The `master` ruleset blocks force pushes and deletion and has no pull request requirement, because the release workflow pushes directly. Every writer can push directly, but ordinary development still goes through pull requests. See [RELEASING.md](RELEASING.md) for releases.
