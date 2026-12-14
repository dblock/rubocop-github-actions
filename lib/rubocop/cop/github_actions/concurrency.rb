# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires a workflow-level `concurrency` group, so superseded runs do not pile up.
      class Concurrency < Base
        MSG = 'Set a `concurrency` group on the workflow.'

        private

        def investigate_workflow(document)
          return if document.key?(document.root, 'concurrency')

          add_offense(document.range(document.entry(document.root, 'jobs').key))
        end
      end
    end
  end
end
