# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::ScriptInjection do
  def offenses(yaml)
    offenses_for(described_class, yaml)
  end

  def run_step(script)
    "on: push\njobs:\n  a:\n    steps:\n      - run: #{script}\n"
  end

  it 'accepts trusted contexts and values passed through env' do
    expect(offenses(run_step('echo ${{ github.sha }} ${{ matrix.ruby }}'))).to be_empty
    expect(offenses("on: push\njobs:\n  a:\n    steps:\n      - run: echo \"$TITLE\"\n        env:\n          TITLE: ${{ github.event.issue.title }}\n")).to be_empty
  end

  it 'reports untrusted contexts inside a run script, at the whole expression' do
    found = offenses(run_step('echo "${{ github.event.pull_request.title }}"'))
    expect(found.map { |offense| offense.location.source }).to eq(['${{ github.event.pull_request.title }}'])
    expect(found.first.message).to eq('Do not put `github.event.pull_request.title` in a script, because anyone can set it. Pass it through `env` instead.')
  end

  it 'reports head_ref, branch names, and commit messages with a wildcard or an index' do
    %w[github.head_ref github.event.pull_request.head.ref github.event.commits.*.message github.event.commits[0].message
       github.event.workflow_run.head_branch github.event.head_commit.author.email].each do |path|
      expect(offenses(run_step("echo ${{ #{path} }}")).size).to eq(1), path
    end
  end

  it 'finds the context inside a larger expression, but not inside a longer name' do
    expect(offenses(run_step("echo ${{ contains(github.event.issue.body, 'x') }}")).size).to eq(1)
    expect(offenses(run_step('echo ${{ github.event.issue.body_text }} ${{ my.github.head_ref }}'))).to be_empty
  end

  it 'reports every expression in a multi-line script' do
    yaml = "on: push\njobs:\n  a:\n    steps:\n      - run: |\n          echo ${{ github.event.issue.title }}\n          echo ${{ github.event.issue.body }}\n"
    expect(offenses(yaml).map(&:line)).to eq([6, 7])
  end

  it 'checks github-script scripts too, and ignores other actions and missing scripts' do
    yaml = "on: push\njobs:\n  a:\n    steps:\n      - uses: actions/github-script@v7\n        with:\n          script: console.log('${{ github.event.issue.title }}')\n      - uses: actions/github-script@v7\n      - uses: other/action@v1\n        with:\n          script: ${{ github.event.issue.title }}\n"
    expect(offenses(yaml).map(&:line)).to eq([7])
  end
end
