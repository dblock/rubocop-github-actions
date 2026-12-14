# Releasing

This procedure is provisional. Release automation does not exist yet, and nothing here authorizes publishing.

## Prepare

- Check that the version in `lib/rubocop/github_actions/version.rb`, the `(Next)` heading in `CHANGELOG.md`, and the README installation instructions agree.
- Run `bundle exec rake` and confirm that GitHub Actions checks pass on the release commit.
- Build the gem with `bundle exec rake build` and inspect it with `gem specification pkg/rubocop-github-actions-<version>.gem files`.

## Publish

Publishing, tags, GitHub releases, and RubyGems trusted-publisher setup each need explicit maintainer authorization. Publish the exact inspected package, then verify the version on RubyGems and the matching tag and release before reporting success. Never overwrite a published version or move an existing tag.
