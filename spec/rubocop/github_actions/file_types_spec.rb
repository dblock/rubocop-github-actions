# frozen_string_literal: true

RSpec.describe RuboCop::GitHubActions::FileTypes do
  let(:config) do
    RuboCop::Config.new({ 'GitHubActions' => { 'Include' => described_class::DEFAULT_INCLUDE } }, '.rubocop.yml')
  end

  it 'recognizes workflow files by the default patterns' do
    expect(described_class.workflow?(config, '.github/workflows/test.yml')).to be(true)
    expect(described_class.workflow?(config, 'nested/.github/workflows/test.yaml')).to be(true)
  end

  it 'does not recognize other files' do
    expect(described_class.workflow?(config, 'config/settings.yml')).to be(false)
    expect(described_class.workflow?(config, '.github/dependabot.yml')).to be(false)
    expect(described_class.workflow?(config, 'lib/workflow.rb')).to be(false)
  end

  it 'ignores missing paths and string sources' do
    expect(described_class.workflow?(config, nil)).to be(false)
    expect(described_class.workflow?(config, RuboCop::AST::ProcessedSource::STRING_SOURCE_NAME)).to be(false)
  end
end
