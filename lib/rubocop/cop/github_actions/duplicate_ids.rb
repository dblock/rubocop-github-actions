# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports a job id that appears twice in `jobs`, and a step `id` that repeats within a job.
      # GitHub rejects the first, and the second makes `steps.<id>` refer to only one of the steps.
      class DuplicateIds < Base
        MSG = 'Duplicate %<kind>s id `%<id>s`.'

        private

        def investigate_workflow(document)
          @document = document
          report(job_ids, 'job')
          document.jobs.each { |job| report(step_ids(job), 'step') }
        end

        def job_ids
          @document.entries(@document.value(@document.root, 'jobs')).map { |job| [job.name, job.key] }
        end

        def step_ids(job)
          nodes = @document.steps(job.value).filter_map { |step| @document.scalar_node(@document.value(step, 'id')) }
          nodes.map { |node| [node.value, node] }
        end

        def report(pairs, kind)
          seen = []
          pairs.each do |id, node|
            add_offense(@document.range(node), message: format(MSG, kind: kind, id: id)) if seen.include?(id)
            seen << id
          end
        end
      end
    end
  end
end
