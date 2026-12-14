# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires `timeout-minutes` on every job that runs steps, so a hung job cannot run for six hours.
      class JobTimeout < Base
        MSG = 'Set `timeout-minutes` on this job.'

        private

        def investigate_workflow(document)
          document.jobs.each do |job|
            next if document.key?(job.value, 'uses') || document.key?(job.value, 'timeout-minutes')

            add_offense(document.range(job.key))
          end
        end
      end
    end
  end
end
