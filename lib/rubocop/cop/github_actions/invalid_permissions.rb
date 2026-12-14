# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports `permissions` with a scope GitHub does not have, or a value other than `read`, `write`, or `none`.
      class InvalidPermissions < Base
        SCOPES = %w[actions attestations checks contents deployments discussions id-token issues models packages pages
                    pull-requests repository-projects security-events statuses].freeze
        VALUES = %w[read write none].freeze
        SHORTHANDS = %w[read-all write-all].freeze
        UNKNOWN_SCOPE = 'Unknown permission scope `%<scope>s`.'
        INVALID_VALUE = 'Permission `%<scope>s` must be `read`, `write`, or `none`, not `%<value>s`.'
        INVALID_SHORTHAND = 'Permissions must be `read-all`, `write-all`, or a mapping, not `%<value>s`.'

        private

        def investigate_workflow(document)
          @document = document
          check(document.value(document.root, 'permissions'))
          document.jobs.each { |job| check(document.value(job.value, 'permissions')) }
        end

        def check(node)
          if @document.mapping?(node)
            @document.entries(node).each { |entry| check_entry(entry) }
          elsif (text = @document.scalar_text(node)) && !SHORTHANDS.include?(text)
            add_offense(@document.range(node), message: format(INVALID_SHORTHAND, value: text))
          end
        end

        def check_entry(entry)
          scope = entry.name
          return if scope.nil?
          return add_offense(@document.range(entry.key), message: format(UNKNOWN_SCOPE, scope: scope)) unless SCOPES.include?(scope)

          value = @document.scalar_text(entry.value)
          return if value.nil? || VALUES.include?(value)

          add_offense(@document.range(entry.value), message: format(INVALID_VALUE, scope: scope, value: value))
        end
      end
    end
  end
end
