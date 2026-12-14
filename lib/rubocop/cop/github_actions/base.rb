# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Base class for cops that inspect a workflow, with a document that knows source positions.
      class Base < RuboCop::Cop::Base
        exclude_from_registry

        def on_new_investigation
          super
          return unless processed_source.github_actions?

          document = processed_source.github_actions_document
          investigate_workflow(document) if document.workflow?
        end

        def on_other_file
          on_new_investigation
        end

        private

        def investigate_workflow(_document)
          raise NotImplementedError, "#{self.class} must implement investigate_workflow."
        end
      end
    end
  end
end
