# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::IfExpression do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |offense| [offense.line, offense.location.source] }
  end

  it 'accepts conditions without or entirely inside an expression' do
    yaml = "on: push\njobs:\n  a:\n    if: github.ref == 'refs/heads/main'\n    steps:\n      - if: ${{ success() }}\n        run: x\n      - if: \"${{ a && b }}\"\n        run: y\n      - run: z\n"
    expect(offenses(yaml)).to be_empty
  end

  it 'reports an expression mixed with text, on jobs and steps' do
    yaml = "on: push\njobs:\n  a:\n    if: ${{ github.ref }} == 'refs/heads/main'\n    steps:\n      - if: \"x && ${{ failure() }}\"\n        run: x\n"
    expect(offenses(yaml)).to eq([[4, "${{ github.ref }} == 'refs/heads/main'"], [6, '"x && ${{ failure() }}"']])
  end

  it 'reports two expressions in one condition' do
    expect(offenses("on: push\njobs:\n  a:\n    if: ${{ a }} && ${{ b }}\n    steps: []\n").size).to eq(1)
  end

  it 'ignores a condition that is not text' do
    expect(offenses("on: push\njobs:\n  a:\n    if: [x]\n    steps: []\n")).to be_empty
  end
end
