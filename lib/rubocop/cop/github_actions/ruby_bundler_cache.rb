# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires `ruby/setup-ruby` to cache gems with `bundler-cache`, instead of a hand-written cache or install step.
      class RubyBundlerCache < Base
        MSG = 'Set `bundler-cache: true` on this step to cache gems.'
        SETUP_RUBY = %r{\Aruby/setup-ruby(@|\z)}

        private

        def investigate_workflow(document)
          document.jobs.each do |job|
            document.steps(job.value).each { |step| check(document, step) }
          end
        end

        def check(document, step)
          uses = document.value(step, 'uses')
          return unless SETUP_RUBY.match?(document.scalar_text(uses).to_s)
          return if enabled?(document.scalar_text(document.value(document.value(step, 'with'), 'bundler-cache')))

          add_offense(document.range(uses))
        end

        def enabled?(value)
          !value.nil? && value != 'false'
        end
      end
    end
  end
end
