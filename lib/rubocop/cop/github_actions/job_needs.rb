# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports `needs` entries that name a job that does not exist, and jobs that need themselves through a cycle.
      class JobNeeds < Base
        UNKNOWN = 'Job `%<name>s` does not exist.'
        CYCLE = 'Job `%<name>s` needs itself through a cycle.'

        private

        def investigate_workflow(document)
          @document = document
          @graph = document.jobs.to_h { |job| [job.name, needs(job)] }
          document.jobs.each { |job| check(job) }
        end

        def check(job)
          needs_nodes(job).each { |node| check_known(node) }
          add_offense(@document.range(job.key), message: format(CYCLE, name: job.name)) if cycle?(job.name)
        end

        def needs_nodes(job)
          node = @document.value(job.value, 'needs')
          nodes = @document.sequence?(node) ? node.children : [node]
          nodes.filter_map { |child| @document.scalar_node(child) }
        end

        def needs(job)
          needs_nodes(job).map(&:value)
        end

        def check_known(node)
          return if @graph.key?(node.value)

          add_offense(@document.range(node), message: format(UNKNOWN, name: node.value))
        end

        def cycle?(name)
          seen = []
          pending = @graph.fetch(name, []).dup
          until pending.empty?
            current = pending.shift
            return true if current == name

            next if seen.include?(current)

            seen << current
            pending.concat(@graph.fetch(current, []))
          end
          false
        end
      end
    end
  end
end
