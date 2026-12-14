# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports a matrix with no values, or a matrix dimension with no values. GitHub fails the job with no runs.
      class EmptyMatrix < Base
        MSG = 'This matrix has no values.'
        EXTRA = %w[include exclude].freeze

        private

        def investigate_workflow(document)
          document.jobs.each do |job|
            matrix = document.entry(document.value(job.value, 'strategy'), 'matrix')
            next unless matrix && document.mapping?(matrix.value)

            check(document, matrix)
          end
        end

        def check(document, matrix)
          dimensions = document.entries(matrix.value).reject { |entry| EXTRA.include?(entry.name) }
          if dimensions.empty?
            add_offense(document.range(matrix.key)) unless document.key?(matrix.value, 'include')
          else
            report_empty(document, dimensions)
          end
        end

        def report_empty(document, dimensions)
          dimensions.each { |entry| add_offense(document.range(entry.key)) if empty?(document, entry.value) }
        end

        def empty?(document, node)
          (document.sequence?(node) || document.mapping?(node)) && node.children.empty?
        end
      end
    end
  end
end
