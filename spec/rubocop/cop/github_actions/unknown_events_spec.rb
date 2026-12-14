# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::UnknownEvents do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |o| [o.line, o.location.source, o.message] }
  end

  it 'accepts known events as text, a list, or a mapping' do
    expect(offenses("on: push\njobs:\n  a: {}\n")).to be_empty
    expect(offenses("on: [push, pull_request]\njobs:\n  a: {}\n")).to be_empty
    expect(offenses("on:\n  workflow_dispatch:\n  schedule:\n    - cron: '0 0 * * *'\njobs:\n  a: {}\n")).to be_empty
  end

  it 'reports unknown events in every form' do
    expect(offenses("on: pushed\njobs:\n  a: {}\n")).to eq([[1, 'pushed', 'Unknown event `pushed`.']])
    expect(offenses("on: [push, pull-request]\njobs:\n  a: {}\n").map { |o| o[1] }).to eq(['pull-request'])
    expect(offenses("on:\n  push:\n  workflow-dispatch:\njobs:\n  a: {}\n").map { |o| o[1] }).to eq(['workflow-dispatch'])
  end

  it 'ignores a missing on, and events that are not plain text' do
    expect(offenses("jobs:\n  a: {}\n")).to be_empty
    expect(offenses("on: [[x]]\njobs:\n  a: {}\n")).to be_empty
  end
end
