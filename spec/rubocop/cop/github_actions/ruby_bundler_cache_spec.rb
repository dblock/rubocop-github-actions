# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::RubyBundlerCache do
  def offenses(steps)
    yaml = "on: push\njobs:\n  test:\n    steps:\n#{steps.gsub(/^/, '      ')}"
    offenses_for(described_class, yaml).map { |offense| [offense.line, offense.location.source] }
  end

  it 'accepts setup-ruby with bundler-cache, and other actions' do
    expect(offenses("- uses: ruby/setup-ruby@v1\n  with: { bundler-cache: true }\n- uses: ruby/setup-ruby\n  with: { bundler-cache: '${{ inputs.cache }}' }\n- uses: actions/checkout@v4\n- run: echo\n")).to be_empty
  end

  it 'reports setup-ruby without it, or with it turned off' do
    expect(offenses("- uses: ruby/setup-ruby@v1\n- uses: ruby/setup-ruby@v1\n  with:\n    bundler-cache: false\n- uses: ruby/setup-ruby@v1\n  with:\n    ruby-version: '4.0'\n"))
      .to eq([[5, 'ruby/setup-ruby@v1'], [6, 'ruby/setup-ruby@v1'], [9, 'ruby/setup-ruby@v1']])
  end
end
