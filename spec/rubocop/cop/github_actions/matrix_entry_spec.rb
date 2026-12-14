# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::MatrixEntry do
  def messages(matrix)
    yaml = "on: push\njobs:\n  test:\n    strategy:\n      matrix:\n#{matrix.gsub(/^/, '        ')}\n    steps: []\n"
    offenses_for(described_class, yaml).map { |offense| [offense.location.source, offense.message] }
  end

  it 'accepts one entry array of inline mappings' do
    expect(messages("entry:\n  - { ruby: '3.3' }\n  - { ruby: '4.0', os: ubuntu-latest }")).to be_empty
  end

  it 'accepts a dynamic matrix, and jobs without one' do
    expect(messages('entry: ${{ fromJSON(needs.setup.outputs.entries) }}')).to be_empty
    expect(offenses_for(described_class, "on: push\njobs:\n  a:\n    runs-on: x\n")).to be_empty
  end

  it 'rejects include and exclude' do
    expect(messages("entry:\n  - { ruby: '4.0' }\ninclude:\n  - { ruby: head }\nexclude: []"))
      .to eq([['include', 'Do not use `include`. List every combination in `entry`.'],
              ['exclude', 'Do not use `exclude`. List every combination in `entry`.']])
  end

  it 'rejects other axes' do
    expect(messages("ruby: ['3.3']")).to eq([['ruby', 'Do not use the axis `ruby`. List explicit combinations in a single `entry` array.']])
  end

  it 'rejects an entry that is not an array' do
    expect(messages("entry:\n  ruby: '3.3'")).to eq([["ruby: '3.3'", 'Make `entry` an array of combinations.']])
  end

  it 'rejects combinations that are not inline mappings' do
    expect(messages("entry:\n  - ruby: '3.3'\n  - plain")).to eq([
                                                                   ["ruby: '3.3'", 'List each combination as an inline mapping, such as `{ ruby: \'4.0\' }`.'],
                                                                   ['plain', 'List each combination as an inline mapping, such as `{ ruby: \'4.0\' }`.']
                                                                 ])
  end
end
