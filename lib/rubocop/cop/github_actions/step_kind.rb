# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires every step to have exactly one of `uses` and `run`.
      class StepKind < Base
        NEITHER = 'This step needs `uses` or `run`.'
        BOTH = 'A step cannot have both `uses` and `run`.'

        private

        def investigate_workflow(document)
          document.all_steps.each do |step|
            uses = document.entry(step, 'uses')
            run = document.entry(step, 'run')
            if uses && run
              add_offense(document.range(run.key), message: BOTH)
            elsif uses.nil? && run.nil?
              add_offense(document.range(document.entries(step).first.key), message: NEITHER)
            end
          end
        end
      end
    end
  end
end
