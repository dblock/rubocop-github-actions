# Releasing

These instructions do not authorize publication. Publishing, tags, GitHub releases, environment changes, and RubyGems trusted-publisher setup each need explicit maintainer authorization. Releases use [ruby-gem-release](https://github.com/dblock/ruby-gem-release) through the manually dispatched `release.yml` workflow, with RubyGems Trusted Publishing and no stored API key. The `ruby-gem-release` gem in the [Gemfile](Gemfile) and the reusable workflow in `release.yml` must be on the same version, so the gem is pinned exactly, and Dependabot updates them together in one pull request.

## One-Time Setup

1. Create the `release` environment: `gh api --method PUT repos/dblock/rubocop-github-actions/environments/release`. Restrict it to the default branch. It needs no required reviewers unless the maintainers want approval before each release.
2. On RubyGems, open the [pending trusted publishers page](https://rubygems.org/profile/oidc/pending_trusted_publishers) and create a trusted publisher for `rubocop-github-actions` with the repository `dblock/rubocop-github-actions`, the workflow `release.yml`, and the environment `release`. Set the workflow repository fields to `dblock` and `ruby-gem-release`, which trusts the reusable workflow.
3. Check the setup with a dry run: `gh workflow run release.yml -f dry-run=true`. It checks the prerequisites, then prepares, tests and builds the release, without pushing or publishing anything. A dry run fails if the changelog has no notes to release.

The default branch ruleset blocks force pushes and deletion for everyone, with no bypass actors. It has no pull request requirement, so the workflow's token can push the release commit, the tag, and the next development commit directly to `master`. That also means every writer can push directly. Ordinary development still goes through pull requests.

## Prepare

- Check that `lib/rubocop/github_actions/version.rb`, the `(Next)` heading in `CHANGELOG.md`, and the README installation instructions agree, and that the changelog has notes for the release.
- Run `bundle exec rake` and `bundle exec rake build`, and confirm that GitHub Actions checks pass on the default branch.
- Inspect the package with `gem specification pkg/rubocop-github-actions-<version>.gem files`. It should hold the runtime code, `config/default.yml`, the documentation, the changelog, and the license.

## Publish

After authorization, dispatch the workflow from the default branch. For the first release, pass the numeric RubyGems account ID that is shown on the pending trusted publishers page:

```sh
gh workflow run release.yml -f rubygems-owner=YOUR_ACCOUNT_ID
```

Later releases omit `rubygems-owner`. To release another version than the checked-in one, pass `-f version=1.2.3`. The workflow tests, builds, and publishes the gem, moves the pending changelog notes under a dated heading, creates the tag and the GitHub release, and bumps the patch version for the next development iteration. The first release publishes the checked-in version, `0.1.0`.

Do not merge into `master` while a release runs. Never overwrite a published version or move an existing tag.

## Verify

After the run, check that the version is on RubyGems, `gem install rubocop-github-actions -v <version>` works in a clean directory, the `v<version>` tag and the GitHub release exist and match the changelog, and `master` holds the next development version with a fresh `(Next)` changelog section. RubyGems can take a few minutes to show a new version. If a run fails partway, inspect what it completed and finish only the missing steps, without republishing.
