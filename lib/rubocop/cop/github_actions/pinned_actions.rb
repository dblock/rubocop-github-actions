# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires `uses` to point at a full commit SHA, so a moved tag cannot change what runs. Does not use the network.
      class PinnedActions < Base
        MSG = 'Pin this action to a full commit SHA.'
        SHA = /@\h{40}\z/

        private

        def investigate_workflow(document)
          document.jobs.each do |job|
            check(document, document.value(job.value, 'uses'))
            document.steps(job.value).each { |step| check(document, document.value(step, 'uses')) }
          end
        end

        def check(document, node)
          reference = document.scalar_text(node)
          return if reference.nil? || local?(reference) || SHA.match?(reference) || allowed?(reference)

          add_offense(document.range(node))
        end

        def local?(reference)
          reference.start_with?('./', 'docker://')
        end

        def allowed?(reference)
          action = reference.split('@').first
          Array(cop_config['AllowedActions']).any? { |pattern| File.fnmatch?(pattern, action) }
        end
      end
    end
  end
end
