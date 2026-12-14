# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires `run` steps to choose a shell, directly or through `defaults.run.shell`, instead of the runner default.
      class RequireRunStepShell < Base
        MSG = 'Set `shell` on this step or in `defaults.run`.'

        private

        def investigate_workflow(document)
          @document = document
          return if default_shell?(document.root)

          document.jobs.each do |job|
            next if default_shell?(job.value)

            document.steps(job.value).each { |step| check(step) }
          end
        end

        def check(step)
          entry = @document.entry(step, 'run')
          return if entry.nil? || @document.key?(step, 'shell')

          add_offense(@document.range(entry.key))
        end

        def default_shell?(mapping)
          @document.key?(@document.value(@document.value(mapping, 'defaults'), 'run'), 'shell')
        end
      end
    end
  end
end
