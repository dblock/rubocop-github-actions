# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires a workflow-level `concurrency` group, so superseded runs do not pile up.
      # Workflows that only other workflows call are skipped, because `github.workflow` there is the caller's name,
      # so a group in the called workflow can collide with the caller's own group.
      class Concurrency < Base
        MSG = 'Set a `concurrency` group on the workflow.'

        private

        def investigate_workflow(document)
          return if document.key?(document.root, 'concurrency') || document.events == ['workflow_call']

          add_offense(document.range(document.entry(document.root, 'jobs').key))
        end
      end
    end
  end
end
