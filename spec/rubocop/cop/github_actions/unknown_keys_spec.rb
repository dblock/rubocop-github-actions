# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::UnknownKeys do
  def offenses(yaml, options: {})
    offenses_for(described_class, yaml, options: options)
  end

  it 'accepts known keys at every level' do
    yaml = "name: x\non: push\njobs:\n  a:\n    runs-on: x\n    timeout-minutes: 1\n    strategy:\n      fail-fast: false\n      matrix: { a: [1] }\n    steps:\n      - id: s\n        uses: x/y@v1\n        with: { a: 1 }\n"
    expect(offenses(yaml)).to be_empty
  end

  it 'reports unknown keys on the key, with a suggestion when one is close' do
    yaml = "name: x\non: push\npermission: {}\njobs:\n  a:\n    runs_on: x\n    strategy:\n      failfast: true\n    steps:\n      - run: x\n        shel: bash\n      - mystery: 1\n"
    expect(offenses(yaml).map { |o| [o.line, o.location.source, o.message] }).to eq(
      [[3, 'permission', 'Unknown workflow key `permission`. Did you mean `permissions`?'],
       [6, 'runs_on', 'Unknown job key `runs_on`. Did you mean `runs-on`?'],
       [8, 'failfast', 'Unknown strategy key `failfast`. Did you mean `fail-fast`?'],
       [11, 'shel', 'Unknown step key `shel`. Did you mean `shell`?'],
       [12, 'mystery', 'Unknown step key `mystery`.']]
    )
  end

  it 'accepts keys listed in AllowedKeys, and skips keys that are not plain text' do
    expect(offenses("on: push\nextra: 1\njobs:\n  a:\n    steps: []\n", options: { 'AllowedKeys' => ['extra'] })).to be_empty
    expect(offenses("on: push\n? [a]\n: b\njobs:\n  a:\n    steps: []\n")).to be_empty
  end
end
