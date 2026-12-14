# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Requires Ruby tools in `run` steps to go through `bundle exec`, so they use the locked gem versions.
      class RubyBundleExec < Base
        MSG = 'Run `%<command>s` through `bundle exec`.'

        private

        def investigate_workflow(document)
          document.jobs.each do |job|
            document.steps(job.value).each do |step|
              node = document.value(step, 'run')
              command = unbundled_command(document.scalar_text(node))
              add_offense(document.range(node), message: format(MSG, command: command)) if command
            end
          end
        end

        def unbundled_command(script)
          return unless script

          commands = Array(cop_config['Commands']).map { |command| Regexp.escape(command.to_s) }
          return if commands.empty?

          pattern = /(?:\A|[;&|(]\s*)(#{commands.join('|')})(?=\s|\z)/
          script.each_line.filter_map { |line| line.strip[pattern, 1] }.first
        end
      end
    end
  end
end
