# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::PinnedActions do
  let(:sha) { 'a' * 40 }

  def uses(*references, options: {}, job: nil)
    steps = references.map { |reference| "      - uses: #{reference}\n" }.join
    yaml = "on: push\njobs:\n  test:\n#{job}    steps:\n#{steps}"
    offenses_for(described_class, yaml, options: options).map { |offense| offense.location.source }
  end

  it 'accepts actions pinned to a commit SHA, local actions, and docker images' do
    expect(uses("actions/checkout@#{sha} # v4", "owner/repo/path@#{sha}", './local', 'docker://alpine:3')).to be_empty
  end

  it 'reports actions pinned to tags, branches, or short SHAs' do
    expect(uses('actions/checkout@v4', 'owner/repo@main', 'owner/repo@abc1234', 'owner/repo'))
      .to eq(['actions/checkout@v4', 'owner/repo@main', 'owner/repo@abc1234', 'owner/repo'])
  end

  it 'checks reusable workflow jobs' do
    yaml = "on: push\njobs:\n  call:\n    uses: owner/repo/.github/workflows/x.yml@v1\n"
    expect(offenses_for(described_class, yaml).map { |offense| offense.location.source }).to eq(['owner/repo/.github/workflows/x.yml@v1'])
  end

  it 'allows configured actions' do
    expect(uses('actions/checkout@v4', 'actions/cache/save@v4', 'other/repo@v1', options: { 'AllowedActions' => ['actions/*'] }))
      .to eq(['other/repo@v1'])
  end
end
