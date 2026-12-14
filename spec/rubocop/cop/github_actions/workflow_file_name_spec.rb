# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::WorkflowFileName do
  def offenses(name, path)
    offenses_for(described_class, "name: #{name}\non: push\njobs:\n  a: {}\n", path: path)
  end

  it 'accepts a file named after the workflow' do
    expect(offenses('Test', '.github/workflows/test.yml')).to be_empty
    expect(offenses('Danger Comment', '.github/workflows/danger-comment.yaml')).to be_empty
    expect(offenses('Test (Ruby 3.3)!', '.github/workflows/test-ruby-3-3.yml')).to be_empty
  end

  it 'reports the expected file name at the workflow name' do
    result = offenses('Lint Code', '.github/workflows/ci.yml')
    expect(result.map { |offense| [offense.line, offense.column, offense.message] })
      .to eq([[1, 6, 'Name this file `lint-code.yml` to match the workflow name.']])
  end

  it 'skips workflows without a name or with an expression in it' do
    expect(offenses_for(described_class, "on: push\njobs:\n  a: {}\n", path: '.github/workflows/ci.yml')).to be_empty
    expect(offenses('${{ github.repository }}', '.github/workflows/ci.yml')).to be_empty
  end
end
