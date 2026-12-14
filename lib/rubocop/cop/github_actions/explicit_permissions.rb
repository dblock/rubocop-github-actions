# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires `permissions` on the workflow, or on every job, so that the token is never implicitly broad.
      class ExplicitPermissions < Base
        MSG = 'Set `permissions` on this job or on the workflow.'

        private

        def investigate_workflow(document)
          return if document.key?(document.root, 'permissions')

          document.jobs.each do |job|
            next if document.key?(job.value, 'permissions')

            add_offense(document.range(job.key))
          end
        end
      end
    end
  end
end
