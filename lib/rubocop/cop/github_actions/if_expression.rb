# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports `if` conditions that mix text with `${{ }}`. GitHub reads such a condition as a non-empty
      # string, so it is always true. Either drop the `${{ }}` or put the whole condition inside it.
      class IfExpression < Base
        MSG = 'Put the whole condition inside `${{ }}`, or drop it. This condition is always true.'

        private

        def investigate_workflow(document)
          document.jobs.each do |job|
            check(document, job.value)
            document.steps(job.value).each { |step| check(document, step) }
          end
        end

        def check(document, mapping)
          node = document.scalar_node(document.value(mapping, 'if'))
          return if node.nil? || whole_expression?(node.value)

          add_offense(document.range(node)) if node.value.include?('${{')
        end

        def whole_expression?(text)
          stripped = text.strip
          stripped.start_with?('${{') && stripped.end_with?('}}') && stripped.scan('${{').size == 1
        end
      end
    end
  end
end
