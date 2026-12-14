# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::RequireRunStepShell do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |offense| [offense.line, offense.location.source] }
  end

  it 'accepts steps with a shell, and steps that are not run steps' do
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - run: echo\n        shell: bash\n      - uses: x/y@v1\n")).to be_empty
  end

  it 'accepts a default shell on the workflow or on the job' do
    expect(offenses("on: push\ndefaults:\n  run:\n    shell: bash\njobs:\n  a:\n    steps:\n      - run: echo\n")).to be_empty
    expect(offenses("on: push\njobs:\n  a:\n    defaults: { run: { shell: bash } }\n    steps:\n      - run: echo\n")).to be_empty
  end

  it 'reports run steps without a shell, at the run key' do
    expect(offenses("on: push\ndefaults:\n  run:\n    working-directory: x\njobs:\n  a:\n    steps:\n      - run: echo\n      - name: Two\n        run: echo\n"))
      .to eq([[8, 'run'], [10, 'run']])
  end

  it 'skips jobs that call reusable workflows' do
    expect(offenses("on: push\njobs:\n  a:\n    uses: o/r/.github/workflows/x.yml@v1\n")).to be_empty
  end
end
