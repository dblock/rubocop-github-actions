# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::RubyBundleExec do
  def messages(run, options: {})
    yaml = "on: push\njobs:\n  test:\n    steps:\n      - name: One\n        run: #{run}\n      - uses: actions/checkout@v4\n"
    offenses_for(described_class, yaml, options: options).map(&:message)
  end

  it 'accepts commands that run through bundle exec, and other commands' do
    expect(messages('bundle exec rake spec')).to be_empty
    expect(messages('gem install rake && echo rubocop')).to be_empty
    expect(messages('echo rspec')).to be_empty
    expect(messages('bundle install')).to be_empty
  end

  it 'reports commands at the start of a script, a line, or after an operator' do
    expect(messages('rake spec')).to eq(['Run `rake` through `bundle exec`.'])
    expect(messages('bundle install && rspec')).to eq(['Run `rspec` through `bundle exec`.'])
    expect(messages('echo ok; rubocop -a')).to eq(['Run `rubocop` through `bundle exec`.'])
    expect(messages("|\n          bundle install\n          rubocop")).to eq(['Run `rubocop` through `bundle exec`.'])
  end

  it 'honors the configured commands' do
    expect(messages('danger', options: { 'Commands' => ['danger'] })).to eq(['Run `danger` through `bundle exec`.'])
    expect(messages('rake', options: { 'Commands' => [] })).to be_empty
  end

  it 'ignores steps without a script' do
    yaml = "on: push\njobs:\n  test:\n    steps:\n      - uses: actions/checkout@v4\n"
    expect(offenses_for(described_class, yaml)).to be_empty
  end
end
