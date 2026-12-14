# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires every concurrency group to say whether it cancels runs in progress, so the choice is visible.
      class PreferCancelInProgress < Base
        MSG = 'Set `cancel-in-progress` in this concurrency group.'

        private

        def investigate_workflow(document)
          [document.root, *document.jobs.map(&:value)].each do |mapping|
            entry = document.entry(mapping, 'concurrency')
            next if entry.nil? || document.key?(entry.value, 'cancel-in-progress')

            add_offense(document.range(entry.key))
          end
        end
      end
    end
  end
end
