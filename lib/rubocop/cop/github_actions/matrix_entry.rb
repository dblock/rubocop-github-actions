# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires a single `entry` array of inline mappings, so every combination is listed explicitly.
      class MatrixEntry < Base
        INCLUDE_MSG = 'Do not use `%<key>s`. List every combination in `entry`.'
        AXIS_MSG = 'Do not use the axis `%<key>s`. List explicit combinations in a single `entry` array.'
        ARRAY_MSG = 'Make `entry` an array of combinations.'
        INLINE_MSG = 'List each combination as an inline mapping, such as `{ ruby: \'4.0\' }`.'

        private

        def investigate_workflow(document)
          @document = document
          document.jobs.each do |job|
            matrix = document.value(document.value(job.value, 'strategy'), 'matrix')
            document.entries(matrix).each { |entry| check(entry) }
          end
        end

        def check(entry)
          case entry.name
          when 'entry' then check_entry(entry.value)
          when 'include', 'exclude' then add_offense(@document.range(entry.key), message: format(INCLUDE_MSG, key: entry.name))
          else add_offense(@document.range(entry.key), message: format(AXIS_MSG, key: entry.key.value))
          end
        end

        def check_entry(node)
          return if @document.scalar_text(node) # A dynamic matrix, such as a `fromJSON` expression.
          return add_offense(@document.range(node), message: ARRAY_MSG) unless @document.sequence?(node)

          node.children.each do |item|
            next if @document.mapping?(item) && item.style == Psych::Nodes::Mapping::FLOW

            add_offense(@document.range(item), message: INLINE_MSG)
          end
        end
      end
    end
  end
end
