# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::PreferCancelInProgress do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |offense| [offense.line, offense.location.source] }
  end

  it 'accepts concurrency groups that set cancel-in-progress' do
    expect(offenses("on: push\nconcurrency:\n  group: a\n  cancel-in-progress: ${{ github.event_name == 'pull_request' }}\njobs:\n  a: {}\n")).to be_empty
  end

  it 'accepts workflows without concurrency, which another cop reports' do
    expect(offenses("on: push\njobs:\n  a: {}\n")).to be_empty
  end

  it 'reports workflow and job concurrency without it, at the key' do
    yaml = "on: push\nconcurrency:\n  group: a\njobs:\n  a:\n    concurrency: single\n  b:\n    concurrency: { group: b, cancel-in-progress: false }\n"
    expect(offenses(yaml)).to eq([[2, 'concurrency'], [6, 'concurrency']])
  end
end
