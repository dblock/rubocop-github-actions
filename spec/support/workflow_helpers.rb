# frozen_string_literal: true

module WorkflowHelpers
  WORKFLOW_PATH = '.github/workflows/test.yml'

  def processed_workflow(yaml, path: WORKFLOW_PATH)
    RuboCop::ProcessedSource.new(yaml, 3.3, path, github_actions: true)
  end

  def offenses_for(cop_class, yaml, options: {}, path: WORKFLOW_PATH)
    config = RuboCop::Config.new({ cop_class.cop_name => { 'Enabled' => true }.merge(options) }, '.rubocop.yml')
    cop = cop_class.new(config)
    RuboCop::Cop::Commissioner.new([cop]).investigate(processed_workflow(yaml, path: path)).offenses
  end
end

RSpec.configure { |config| config.include WorkflowHelpers }
