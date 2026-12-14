# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::DeprecatedCommands do
  def offenses(yaml)
    offenses_for(described_class, yaml)
  end

  it 'accepts the environment files and other echo commands' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - run: echo \"x=1\" >> \"$GITHUB_OUTPUT\"\n      - run: echo '::warning::careful'\n")).to be_empty
  end

  it 'reports each disabled command at its position, with advice' do
    yaml = "on: push\njobs:\n  a:\n    steps:\n      - run: echo \"::set-output name=a::1\"\n      - run: |\n          echo ::add-path::/x\n          echo ::set-env name=A::1\n      - run: echo ::save-state name=a::1\n"
    found = offenses(yaml)
    expect(found.map { |offense| [offense.line, offense.location.source] })
      .to eq([[5, '::set-output'], [7, '::add-path'], [8, '::set-env'], [9, '::save-state']])
    expect(found.first.message).to eq('The `::set-output` command is disabled, write to the file in `$GITHUB_OUTPUT` instead.')
  end

  it 'ignores steps without a run script, and a command inside a longer word' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - uses: x/y@v1\n      - run: echo ::set-outputs\n")).to be_empty
  end
end
