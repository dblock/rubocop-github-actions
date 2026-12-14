# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::OutdatedActions do
  let(:options) { { 'MinimumVersions' => { 'actions/checkout' => 7, 'actions/cache' => 6 } } }
  let(:sha) { 'a' * 40 }

  def offenses(uses, opts = options)
    yaml = "on: push\njobs:\n  a:\n    steps:\n#{uses.map { |line| "      - uses: #{line}\n" }.join}"
    offenses_for(described_class, yaml, options: opts).map { |o| [o.line, o.location.source, o.message] }
  end

  it 'accepts current versions and actions that are not listed' do
    expect(offenses(['actions/checkout@v7', 'actions/checkout@v7.0.1', 'actions/checkout@v8', 'other/action@v1'])).to be_empty
  end

  it 'reports an older tag, at the uses value' do
    expect(offenses(['actions/checkout@v4', 'actions/cache@v5.0.1'])).to eq(
      [[5, 'actions/checkout@v4', '`actions/checkout` v4 is outdated, use v7 or later.'],
       [6, 'actions/cache@v5.0.1', '`actions/cache` v5.0.1 is outdated, use v6 or later.']]
    )
  end

  it 'reads the version from the comment after a commit SHA' do
    expect(offenses(["actions/checkout@#{sha} # v4.1.0"]).map { |o| o[1] }).to eq(["actions/checkout@#{sha}"])
    expect(offenses(["actions/checkout@#{sha} # v7.0.1"])).to be_empty
  end

  it 'does not read a version from a commit SHA that starts with a digit' do
    expect(offenses(["actions/checkout@#{'3d' * 20}", "actions/checkout@#{'3d' * 20} # v7.0.1"])).to be_empty
  end

  it 'skips references without a version, local actions, and an empty configuration' do
    expect(offenses(['actions/checkout@main', "actions/checkout@#{sha}", "actions/checkout@#{sha} # latest", 'actions/checkout', './local'])).to be_empty
    expect(offenses(['actions/checkout@v1'], { 'MinimumVersions' => {} })).to be_empty
  end
end
