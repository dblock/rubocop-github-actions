# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports events in `on` that GitHub does not have, such as `pull-request` for `pull_request`.
      class UnknownEvents < Base
        EVENTS = %w[branch_protection_rule check_run check_suite create delete deployment deployment_status discussion
                    discussion_comment fork gollum issue_comment issues label merge_group milestone page_build project
                    project_card project_column public pull_request pull_request_review pull_request_review_comment
                    pull_request_target push registry_package release repository_dispatch schedule status watch
                    workflow_call workflow_dispatch workflow_run].freeze
        MSG = 'Unknown event `%<event>s`.'

        private

        def investigate_workflow(document)
          on = document.value(document.root, 'on')
          nodes = if document.mapping?(on)
                    document.entries(on).map(&:key)
                  elsif document.sequence?(on)
                    on.children
                  else
                    [on]
                  end
          nodes.each { |node| check(document, node) }
        end

        def check(document, node)
          event = document.scalar_text(node)
          return if event.nil? || EVENTS.include?(event)

          add_offense(document.range(node), message: format(MSG, event: event))
        end
      end
    end
  end
end
