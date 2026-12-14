# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports `schedule` entries whose `cron` is not five valid POSIX cron fields.
      class InvalidCron < Base
        MSG = 'Invalid cron expression `%<cron>s`: %<reason>s.'
        FIELDS = [
          ['minute', 0..59, nil], ['hour', 0..23, nil], ['day of the month', 1..31, nil],
          ['month', 1..12, %w[JAN FEB MAR APR MAY JUN JUL AUG SEP OCT NOV DEC]],
          ['day of the week', 0..6, %w[SUN MON TUE WED THU FRI SAT]]
        ].freeze

        private

        def investigate_workflow(document)
          schedule = document.value(document.value(document.root, 'on'), 'schedule')
          return unless document.sequence?(schedule)

          schedule.children.each do |item|
            node = document.scalar_node(document.value(item, 'cron'))
            check(document, node) if node
          end
        end

        def check(document, node)
          reason = problem(node.value.split)
          add_offense(document.range(node), message: format(MSG, cron: node.value, reason: reason)) if reason
        end

        def problem(fields)
          return 'expected five fields' unless fields.size == 5

          FIELDS.zip(fields).each do |(name, range, names), field|
            return "invalid #{name} `#{field}`" unless valid?(field, range, names)
          end
          nil
        end

        def valid?(field, range, names)
          field.split(',', -1).all? { |part| valid_part?(part, range, names) }
        end

        def valid_part?(part, range, names)
          base, step = part.split('/', 2)
          return false if base.nil? || (step && !step.match?(/\A[1-9]\d*\z/))
          return true if base == '*'

          low, high = base.split('-', 2)
          [low, high].compact.all? { |value| in_range?(value, range, names) } && ordered?(low, high, names)
        end

        def in_range?(value, range, names)
          number = names&.index(value.upcase)&.+(range.begin) || (Integer(value, 10) if value.match?(/\A\d+\z/))
          !number.nil? && range.cover?(number)
        end

        def ordered?(low, high, names)
          return true if high.nil?

          to_number(low, names) <= to_number(high, names)
        end

        def to_number(value, names)
          names&.index(value.upcase) || value.to_i
        end
      end
    end
  end
end
