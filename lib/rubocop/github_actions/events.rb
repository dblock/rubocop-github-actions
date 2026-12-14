# frozen_string_literal: true

module RuboCop
  module GitHubActions
    # The events of a workflow, from its `on` key.
    module Events
      # The nodes of the events in `on`, whether it is a name, a list, or a mapping.
      def event_nodes
        on = value(root, 'on')
        return entries(on).map(&:key) if mapping?(on)

        sequence?(on) ? on.children : [on]
      end

      def events
        event_nodes.filter_map { |node| scalar_text(node) }
      end
    end
  end
end
