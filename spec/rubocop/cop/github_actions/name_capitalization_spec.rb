# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::NameCapitalization do
  def names(yaml, options: {})
    offenses_for(described_class, yaml, options: options).map { |offense| offense.location.source }
  end

  def workflow(name: 'Test', job: 'Run Tests', step: 'Send Coverage to Coveralls')
    "name: #{name}\non: push\njobs:\n  test:\n    name: #{job}\n    steps:\n      - name: #{step}\n"
  end

  it 'accepts title case workflow, job, and step names' do
    expect(names(workflow)).to be_empty
  end

  it 'reports each name that is not title case, at the value' do
    expect(names(workflow(name: 'run the tests', job: 'run tests', step: 'Send coverage To coveralls')))
      .to eq(['run the tests', 'run tests', 'Send coverage To coveralls'])
  end

  it 'lowercases minor words except at the edges' do
    expect(names(workflow(name: 'The Tests Of Ruby'))).to eq(['The Tests Of Ruby'])
    expect(names(workflow(name: 'Tests of Ruby to Run'))).to be_empty
    expect(names(workflow(name: 'to Run'))).to eq(['to Run'])
    expect(names(workflow(name: 'Run for'))).to eq(['Run for'])
  end

  it 'accepts acronyms, mixed case words, numbers, and punctuation' do
    expect(names(workflow(name: 'Test macOS (Ruby 3.3) on CI, GitHub: 2nd Pass'))).to be_empty
  end

  it 'checks the text around expressions' do
    expect(names(workflow(name: 'Test (Ruby ${{ matrix.entry.ruby }})'))).to be_empty
    expect(names(workflow(name: 'test (Ruby ${{ matrix.entry.ruby }})'))).to eq(['test (Ruby ${{ matrix.entry.ruby }})'])
  end

  it 'allows ignored words as written' do
    expect(names(workflow(name: 'Install npm'), options: { 'IgnoredWords' => ['npm'] })).to be_empty
    expect(names(workflow(name: 'Install npm'))).to eq(['Install npm'])
  end

  it 'honors configured minor words' do
    expect(names(workflow(name: 'Run And Test', step: 'Run'), options: { 'MinorWords' => [] })).to be_empty
    expect(names(workflow(name: 'Run And Test', step: 'Run'), options: { 'MinorWords' => ['and'] })).to eq(['Run And Test'])
    expect(names(workflow(name: 'Tests on Ruby'))).to be_empty
  end

  it 'skips missing and non-scalar names' do
    expect(names("on: push\njobs:\n  test:\n    steps:\n      - run: echo\n      - name: [a]\n")).to be_empty
  end
end
