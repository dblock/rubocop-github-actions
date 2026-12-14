# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::Concurrency do
  def offenses(yaml)
    offenses_for(described_class, yaml)
  end

  it 'accepts a workflow with a concurrency group' do
    expect(offenses(<<~YAML)).to be_empty
      on: push
      concurrency:
        group: ${{ github.workflow }}-${{ github.ref }}
      jobs:
        test:
          runs-on: ubuntu-latest
    YAML
  end

  it 'reports a workflow without one at its jobs key' do
    result = offenses(<<~YAML)
      on: push
      jobs:
        test:
          runs-on: ubuntu-latest
    YAML
    expect(result.map { |offense| [offense.line, offense.column, offense.location.source] }).to eq([[2, 0, 'jobs']])
    expect(result.first.message).to eq('Set a `concurrency` group on the workflow.')
  end

  it 'skips workflows that only other workflows call, in every form of on' do
    ['workflow_call', '[workflow_call]', "\n  workflow_call:\n    inputs: {}"].each do |on|
      expect(offenses("on: #{on}\njobs:\n  a:\n    steps: []\n")).to be_empty
    end
  end

  it 'still reports a workflow that other workflows call and that runs on its own events' do
    expect(offenses("on: [push, workflow_call]\njobs:\n  a:\n    steps: []\n").size).to eq(1)
  end
end
