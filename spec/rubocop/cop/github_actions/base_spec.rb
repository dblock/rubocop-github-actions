# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::Base do
  it 'requires subclasses to implement the investigation' do
    stub_const('RuboCop::Cop::GitHubActions::Incomplete', Class.new(described_class) { exclude_from_registry })
    expect { offenses_for(RuboCop::Cop::GitHubActions::Incomplete, "on: push\njobs:\n  a: {}\n") }
      .to raise_error(NotImplementedError, /must implement investigate_workflow/)
  end

  it 'does not inspect Ruby sources' do
    source = RuboCop::ProcessedSource.new("puts 'hi'\n", 3.3, 'app.rb')
    cop = RuboCop::Cop::GitHubActions::JobTimeout.new(RuboCop::Config.new({}, '.rubocop.yml'))
    expect(RuboCop::Cop::Commissioner.new([cop]).investigate(source).offenses).to be_empty
  end
end
