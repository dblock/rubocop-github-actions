# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports the workflow commands that GitHub disabled, such as `::set-output`, in `run` scripts.
      class DeprecatedCommands < Base
        COMMANDS = {
          'set-output' => 'write to the file in `$GITHUB_OUTPUT`',
          'save-state' => 'write to the file in `$GITHUB_STATE`',
          'set-env' => 'write to the file in `$GITHUB_ENV`',
          'add-path' => 'write to the file in `$GITHUB_PATH`'
        }.freeze
        PATTERN = /::(#{COMMANDS.keys.join('|')})\b/
        MSG = 'The `::%<command>s` command is disabled, %<advice>s instead.'

        private

        def investigate_workflow(document)
          document.run_scripts.each do |script|
            range = document.range(script)
            range.source.scan(PATTERN) { report(range, Regexp.last_match) }
          end
        end

        def report(range, match)
          command = match[1]
          start = range.begin_pos + match.begin(0)
          add_offense(range.with(begin_pos: start, end_pos: start + match[0].length),
                      message: format(MSG, command: command, advice: COMMANDS.fetch(command)))
        end
      end
    end
  end
end
