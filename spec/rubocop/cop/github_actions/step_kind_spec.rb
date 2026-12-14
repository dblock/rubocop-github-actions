# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::StepKind do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |o| [o.line, o.location.source, o.message] }
  end

  it 'accepts steps with only uses or only run' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - uses: x/y@v1\n      - run: echo\n")).to be_empty
  end

  it 'reports a step with neither, at its first key' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - name: Lost\n        with: {}\n"))
      .to eq([[5, 'name', 'This step needs `uses` or `run`.']])
  end

  it 'reports a step with both, at the run key' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - uses: x/y@v1\n        run: echo\n"))
      .to eq([[6, 'run', 'A step cannot have both `uses` and `run`.']])
  end
end
