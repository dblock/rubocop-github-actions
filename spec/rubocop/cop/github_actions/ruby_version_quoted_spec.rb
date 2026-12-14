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

  it 'reports plain numeric versions in with and in matrices' do
    body = "strategy:\n  matrix:\n    entry:\n      - { ruby: 3.10 }\n      - { ruby: '4.0' }\n    ruby: [3.3, '3.4', 4]\n" \
           "steps:\n  - with:\n      ruby-version: 3.10\n"
    expect(versions(body)).to eq([[7, '3.10'], [9, '3.3'], [9, '4'], [12, '3.10']])
  end

  it 'honors the configured keys' do
    expect(versions("steps:\n  - with: { ruby-version: 3.3, version: 3.4 }\n", options: { 'Keys' => ['version'] }))
      .to eq([[5, '3.4']])
  end
end
