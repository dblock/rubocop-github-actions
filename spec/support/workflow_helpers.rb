# frozen_string_literal: true

module WorkflowHelpers
  WORKFLOW_PATH = '.github/workflows/test.yml'

  def processed_workflow(yaml, path: WORKFLOW_PATH)
    RuboCop::ProcessedSource.new(yaml, 3.3, path, github_actions: true)
  end

  DEFAULT_CONFIG = YAML.safe_load_file(File.expand_path('../../config/default.yml', __dir__)).freeze

  def offenses_for(cop_class, yaml, options: {}, path: WORKFLOW_PATH)
    settings = DEFAULT_CONFIG.fetch(cop_class.cop_name, {}).merge('Enabled' => true).merge(options)
    config = RuboCop::Config.new({ cop_class.cop_name => settings }, '.rubocop.yml')
    cop = cop_class.new(config)
    source = processed_workflow(yaml, path: path)
    source.config = config
    source.registry = RuboCop::Cop::Registry.global
    RuboCop::Cop::Commissioner.new([cop]).investigate(source).offenses
  end
end

RSpec.configure { |config| config.include WorkflowHelpers }
