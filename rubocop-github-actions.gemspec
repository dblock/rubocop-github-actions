# frozen_string_literal: true

require_relative 'lib/rubocop/github_actions/version'

Gem::Specification.new do |spec|
  spec.name = 'rubocop-github-actions'
  spec.version = RuboCop::GitHubActions::VERSION
  spec.authors = ['Daniel (dB.) Doubrovkine']
  spec.email = ['dblock@users.noreply.github.com']
  spec.summary = 'Policy and style cops for GitHub Actions workflows.'
  spec.description = 'RuboCop cops that check the policy and style of GitHub Actions workflows, with Ruby-specific recommendations.'
  spec.homepage = 'https://github.com/dblock/rubocop-github-actions'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3'
  spec.metadata = {
    'allowed_push_host' => 'https://rubygems.org',
    'source_code_uri' => spec.homepage,
    'changelog_uri' => "#{spec.homepage}/blob/master/CHANGELOG.md",
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'rubygems_mfa_required' => 'true',
    'default_lint_roller_plugin' => 'RuboCop::GitHubActions::Plugin'
  }
  spec.files = Dir['lib/**/*.rb', 'config/**/*.yml', 'docs/**/*.md', 'assets/**/*'] +
               %w[README.md CHANGELOG.md CONTRIBUTING.md DESIGN.md RELEASING.md LICENSE.txt]
  spec.require_paths = ['lib']
  spec.add_dependency 'lint_roller', '~> 1.1'
  spec.add_dependency 'rubocop', '>= 1.72.1', '< 2'
end
