# frozen_string_literal: true

require 'did_you_mean'

module RuboCop
  module Cop
    module GitHubActions
      # Reports keys that GitHub does not know at the workflow, job, and step level, usually a typo such as
      # `timeout-minute`. A misspelled key is silently ignored, so the setting never applies.
      class UnknownKeys < Base
        MSG = 'Unknown %<level>s key `%<key>s`.'
        SUGGESTION = ' Did you mean `%<suggestion>s`?'
        LEVELS = {
          workflow: %w[name run-name on permissions env defaults concurrency jobs],
          job: %w[name permissions needs if runs-on snapshot environment concurrency outputs env defaults steps
                  timeout-minutes strategy continue-on-error container services uses with secrets],
          step: %w[id if name uses run working-directory shell with env continue-on-error timeout-minutes],
          strategy: %w[matrix fail-fast max-parallel]
        }.freeze

        private

        def investigate_workflow(document)
          @document = document
          check(:workflow, document.root)
          document.jobs.each do |job|
            check(:job, job.value)
            check(:strategy, document.value(job.value, 'strategy'))
            document.steps(job.value).each { |step| check(:step, step) }
          end
        end

        def check(level, mapping)
          known = known_keys(level)
          @document.entries(mapping).each do |entry|
            next if entry.name.nil? || known.include?(entry.name)

            add_offense(@document.range(entry.key), message: message(level, entry.name, known))
          end
        end

        def known_keys(level)
          LEVELS.fetch(level) + Array(cop_config['AllowedKeys']).map(&:to_s)
        end

        def message(level, key, known)
          text = format(MSG, level: level, key: key)
          suggestion = DidYouMean::SpellChecker.new(dictionary: known).correct(key).first
          suggestion ? text + format(SUGGESTION, suggestion: suggestion) : text
        end
      end
    end
  end
end
