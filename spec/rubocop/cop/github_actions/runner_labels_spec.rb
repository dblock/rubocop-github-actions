# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::RunnerLabels do
  def offenses(yaml, options: {})
    offenses_for(described_class, yaml, options: options).map { |o| [o.line, o.location.source, o.message] }
  end

  def job(runs_on, extra = '')
    "on: push\njobs:\n  a:\n    runs-on: #{runs_on}\n#{extra}    steps: []\n"
  end

  it 'accepts hosted runners, as text or a list' do
    expect(offenses(job('ubuntu-latest'))).to be_empty
    expect(offenses(job('[ubuntu-24.04-arm]'))).to be_empty
  end

  it 'reports unknown labels, at the label' do
    expect(offenses(job('ubuntu-20.04'))).to eq([[4, 'ubuntu-20.04', 'Unknown runner label `ubuntu-20.04`.']])
    expect(offenses(job('[ubuntu-latest, linux-big]')).map { |o| o[1] }).to eq(['linux-big'])
  end

  it 'accepts custom labels from AdditionalLabels' do
    expect(offenses(job('big-runner'), options: { 'AdditionalLabels' => ['big-runner'] })).to be_empty
  end

  it 'skips self-hosted runners, groups, and expressions' do
    expect(offenses(job('[self-hosted, gpu]'))).to be_empty
    expect(offenses(job("\n      group: mine"))).to be_empty
    expect(offenses(job('${{ inputs.runner }}'))).to be_empty
    expect(offenses("on: push\njobs:\n  a:\n    steps: []\n")).to be_empty
  end

  it 'checks the values of a matrix reference, in a dimension or in entries' do
    dimension = job('${{ matrix.os }}', "    strategy:\n      matrix:\n        os: [ubuntu-latest, ubuntu-18.04]\n")
    expect(offenses(dimension).map { |o| o[1] }).to eq(['ubuntu-18.04'])
    entries = job('${{ matrix.entry.os }}', "    strategy:\n      matrix:\n        entry:\n          - { os: ubuntu-latest, ruby: '3.3' }\n          - { os: windows-2016, ruby: '4.0' }\n")
    expect(offenses(entries).map { |o| o[1] }).to eq(['windows-2016'])
  end

  it 'finds nothing for a matrix reference without values' do
    expect(offenses(job('${{ matrix.os }}'))).to be_empty
    expect(offenses(job('${{ matrix.os.name }}', "    strategy:\n      matrix:\n        os: [a, b]\n"))).to be_empty
  end
end
