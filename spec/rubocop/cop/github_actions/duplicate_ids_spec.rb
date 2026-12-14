# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::DuplicateIds do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |o| [o.line, o.location.source, o.message] }
  end

  it 'accepts unique job ids, unique step ids, and the same step id in different jobs' do
    yaml = "on: push\njobs:\n  a:\n    steps:\n      - id: x\n      - id: y\n      - run: z\n  b:\n    steps:\n      - id: x\n"
    expect(offenses(yaml)).to be_empty
  end

  it 'reports the second job with the same id' do
    expect(offenses("on: push\njobs:\n  a:\n    steps: []\n  a:\n    steps: []\n"))
      .to eq([[5, 'a', 'Duplicate job id `a`.']])
  end

  it 'reports a step id that repeats within a job' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - id: x\n      - id: x\n      - id: x\n"))
      .to eq([[6, 'x', 'Duplicate step id `x`.'], [7, 'x', 'Duplicate step id `x`.']])
  end
end
