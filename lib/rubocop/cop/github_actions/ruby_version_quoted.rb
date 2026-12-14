# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires Ruby versions to be strings, because YAML reads an unquoted `3.10` as the number 3.1.
      class RubyVersionQuoted < Base
        MSG = 'Quote this Ruby version, because YAML reads it as a number.'
        NUMBER = /\A\d+(\.\d+)?\z/

        private

        def investigate_workflow(document)
          keys = Array(cop_config['Keys']).map(&:to_s)
          document.each_entry.each do |entry|
            next unless keys.include?(entry.name)

            versions(document, entry.value).each { |version| check(document, version) }
          end
        end

        def versions(document, node)
          document.sequence?(node) ? node.children : [node]
        end

        def check(document, node)
          return unless node.is_a?(Psych::Nodes::Scalar) && node.style == Psych::Nodes::Scalar::PLAIN
          return unless NUMBER.match?(node.value)

          add_offense(document.range(node))
        end
      end
    end
  end
end
