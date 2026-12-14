# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports actions used at an older major version than `MinimumVersions` lists. The version comes from the
      # tag, or from the `# v1.2.3` comment after a commit SHA.
      class OutdatedActions < Base
        MSG = '`%<action>s` %<used>s is outdated, use v%<minimum>s or later.'
        SHA = /\A\h{40}\z/
        VERSION = /\Av?(\d+)/

        private

        def investigate_workflow(document)
          @document = document
          minimums = cop_config['MinimumVersions'] || {}
          document.all_steps.each do |step|
            node = document.scalar_node(document.value(step, 'uses'))
            check(node, minimums) if node
          end
        end

        def check(node, minimums)
          action, reference = node.value.split('@', 2)
          minimum = minimums[action]
          return if minimum.nil? || reference.nil?

          used = version(node, reference)
          return if used.nil? || used[VERSION, 1].to_i >= minimum

          add_offense(@document.range(node), message: format(MSG, action: action, used: used, minimum: minimum))
        end

        def version(node, reference)
          return reference if reference.match?(VERSION)
          return unless reference.match?(SHA)

          rest = @document.buffer.source[@document.range(node).end_pos..][/\A[^\n]*/]
          rest[/#\s*(v?\d[\w.]*)/, 1]
        end
      end
    end
  end
end
