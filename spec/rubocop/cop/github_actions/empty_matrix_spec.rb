# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::EmptyMatrix do
  def offenses(matrix)
    yaml = "on: push\njobs:\n  a:\n    strategy:\n      matrix:\n#{matrix.gsub(/^/, '        ')}\n    steps: []\n"
    offenses_for(described_class, yaml).map { |o| [o.line, o.location.source] }
  end

  it 'accepts matrices with values, an include list, and expressions' do
    expect(offenses("ruby: ['3.3']")).to be_empty
    expect(offenses("include:\n  - ruby: '3.3'")).to be_empty
    expect(offenses("ruby: ['3.3']\nexclude: []")).to be_empty
    expect(offenses('ruby: ${{ fromJSON(x) }}')).to be_empty
  end

  it 'reports a matrix without dimensions, at the matrix key' do
    expect(offenses('{}')).to eq([[5, 'matrix']])
    expect(offenses('exclude: []')).to eq([[5, 'matrix']])
  end

  it 'reports a dimension without values, at the dimension key' do
    expect(offenses("ruby: ['3.3']\nos: []")).to eq([[7, 'os']])
  end

  it 'skips jobs without a matrix, and a matrix that is an expression' do
    expect(offenses_for(described_class, "on: push\njobs:\n  a:\n    steps: []\n")).to be_empty
    expect(offenses_for(described_class, "on: push\njobs:\n  a:\n    strategy:\n      matrix: ${{ x }}\n    steps: []\n")).to be_empty
  end
end
