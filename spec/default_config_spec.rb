# frozen_string_literal: true

RSpec.describe 'default configuration' do
  let(:config) { YAML.safe_load_file(File.expand_path('../config/default.yml', __dir__)) }
  let(:cops) { config.select { |name, _| name.start_with?('GitHubActions/') } }

  it 'enables only the cops that prevent security or correctness problems' do
    enabled = cops.select { |_, settings| settings['Enabled'] }.keys
    expect(enabled).to contain_exactly(
      'GitHubActions/ExplicitPermissions', 'GitHubActions/JobTimeout', 'GitHubActions/Concurrency',
      'GitHubActions/PinnedActions', 'GitHubActions/RubyVersionQuoted', 'GitHubActions/DeprecatedCommands',
      'GitHubActions/ScriptInjection', 'GitHubActions/IfExpression', 'GitHubActions/UnknownKeys',
      'GitHubActions/JobNeeds', 'GitHubActions/DuplicateIds', 'GitHubActions/InvalidPermissions',
      'GitHubActions/UnknownEvents', 'GitHubActions/InvalidCron', 'GitHubActions/StepKind', 'GitHubActions/EmptyMatrix'
    )
  end

  it 'configures every cop class' do
    classes = RuboCop::Cop::GitHubActions.constants.map { |name| RuboCop::Cop::GitHubActions.const_get(name) }
    names = classes.select { |klass| klass < RuboCop::Cop::GitHubActions::Base }.map(&:cop_name)
    expect(cops.keys).to match_array(names)
  end

  it 'documents every cop' do
    guide = File.read(File.expand_path('../docs/cops.md', __dir__))
    expect(cops.keys.reject { |name| guide.include?("## #{name}\n") }).to eq([])
  end
end
