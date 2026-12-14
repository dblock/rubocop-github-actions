# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports `runs-on` labels that are not GitHub-hosted runners, such as a removed `ubuntu-20.04` or a typo.
      # Labels in a matrix are checked too. Jobs on `self-hosted` runners, groups, and other expressions are skipped.
      class RunnerLabels < Base
        MSG = 'Unknown runner label `%<label>s`.'
        MATRIX_REFERENCE = /\A\$\{\{\s*matrix\.([\w.-]+)\s*\}\}\z/

        private

        def investigate_workflow(document)
          @document = document
          @known = Array(cop_config['Labels']) + Array(cop_config['AdditionalLabels'])
          document.jobs.each { |job| check(job) }
        end

        def check(job)
          nodes = label_nodes(job)
          return if nodes.any? { |node| node.value == 'self-hosted' }

          nodes.each do |node|
            next if node.value.include?('${{') || @known.include?(node.value)

            add_offense(@document.range(node), message: format(MSG, label: node.value))
          end
        end

        def label_nodes(job)
          runs_on = @document.value(job.value, 'runs-on')
          nodes = @document.sequence?(runs_on) ? runs_on.children : [runs_on]
          nodes.filter_map { |node| @document.scalar_node(node) }.flat_map { |node| expand(job, node) }
        end

        # A label that reads `${{ matrix.os }}` stands for the values in the matrix.
        def expand(job, node)
          reference = node.value[MATRIX_REFERENCE, 1]
          return [node] unless reference

          matrix = @document.value(@document.value(job.value, 'strategy'), 'matrix')
          resolve(matrix, reference.split('.')).filter_map { |value| @document.scalar_node(value) }
        end

        def resolve(node, path)
          if @document.sequence?(node)
            node.children.flat_map { |child| resolve(child, path) }
          elsif path.empty?
            [node]
          elsif @document.mapping?(node)
            resolve(@document.value(node, path.first), path.drop(1))
          else
            []
          end
        end
      end
    end
  end
end
