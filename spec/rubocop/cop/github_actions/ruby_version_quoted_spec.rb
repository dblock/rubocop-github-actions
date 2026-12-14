# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::RubyVersionQuoted do
  def versions(body, options: {})
    yaml = "on: push\njobs:\n  test:\n#{body.gsub(/^/, '    ')}"
    offenses_for(described_class, yaml, options: options).map { |offense| [offense.line, offense.location.source] }
  end

  it 'accepts quoted versions, names, and versions that are already strings' do
    expect(versions("steps:\n  - uses: ruby/setup-ruby@v1\n    with:\n      ruby-version: '3.10'\n")).to be_empty
    expect(versions("steps:\n  - with: { ruby-version: head }\n  - with: { ruby-version: 3.3.1 }\n")).to be_empty
    expect(versions("steps:\n  - with: { ruby-version: \"4.0\" }\n  - with: { ruby-version: ${{ matrix.entry.ruby }} }\n")).to be_empty
  end

  it 'reports plain decimal versions in with and in matrices, and accepts integers' do
    body = "strategy:\n  matrix:\n    entry:\n      - { ruby: 3.10 }\n      - { ruby: '4.0' }\n    ruby: [3.3, '3.4', 4.0, 4]\n" \
           "steps:\n  - with:\n      ruby-version: 3.10\n"
    expect(versions(body)).to eq([[7, '3.10'], [9, '3.3'], [9, '4.0'], [12, '3.10']])
  end

  it 'reports integers too with EnforcedStyle all' do
    body = "steps:\n  - with: { ruby-version: 3.3 }\n  - with: { ruby-version: 4 }\n  - with: { ruby-version: '4' }\n"
    expect(versions(body).map(&:last)).to eq(%w[3.3])
    expect(versions(body, options: { 'EnforcedStyle' => 'all' }).map(&:last)).to eq(%w[3.3 4])
  end

  it 'honors the configured keys' do
    expect(versions("steps:\n  - with: { ruby-version: 3.10, version: 3.10 }\n", options: { 'Keys' => ['version'] }))
      .to eq([[5, '3.10']])
  end
end
