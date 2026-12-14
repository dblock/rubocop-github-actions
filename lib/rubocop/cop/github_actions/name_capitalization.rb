# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Checks that workflow, job, and step names use title case.
      class NameCapitalization < Base
        MSG = 'Use title case for this name.'
        EXPRESSION = /\$\{\{.*?\}\}/m

        private

        def investigate_workflow(document)
          @document = document
          check(document.value(document.root, 'name'))
          document.jobs.each do |job|
            check(document.value(job.value, 'name'))
            document.steps(job.value).each { |step| check(document.value(step, 'name')) }
          end
        end

        def check(node)
          text = @document.scalar_text(node)
          return unless text

          words = text.gsub(EXPRESSION, ' ').split
          return if words.each_with_index.all? { |word, index| title_case?(word, index.zero? || index == words.size - 1) }

          add_offense(@document.range(node))
        end

        def title_case?(word, edge)
          core = word.gsub(/\A[^\p{L}\p{N}]+|[^\p{L}\p{N}]+\z/, '')
          return true if core.empty? || core.match?(/\A\p{N}/) || ignored?(core)
          return core.match?(/\A\p{Lu}/) || core.match?(/\p{Lu}/) if edge || !minor?(core)

          core == core.downcase
        end

        def minor?(word)
          Array(cop_config['MinorWords']).map { |minor| minor.to_s.downcase }.include?(word.downcase)
        end

        def ignored?(word)
          Array(cop_config['IgnoredWords']).map(&:to_s).include?(word)
        end
      end
    end
  end
end
