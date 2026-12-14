# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Reports `${{ }}` expressions in scripts that insert text an outsider controls, such as an issue title.
      # The text becomes part of the script, so it can run commands. Pass it through `env` instead.
      class ScriptInjection < Base
        MSG = 'Do not put `%<path>s` in a script, because anyone can set it. Pass it through `env` instead.'
        EXPRESSION = /\$\{\{(.*?)\}\}/m
        UNTRUSTED = %w[
          github.head_ref
          github.event.issue.title github.event.issue.body
          github.event.pull_request.title github.event.pull_request.body
          github.event.pull_request.head.ref github.event.pull_request.head.label
          github.event.pull_request.head.repo.default_branch
          github.event.comment.body github.event.review.body github.event.review_comment.body
          github.event.discussion.title github.event.discussion.body
          github.event.pages.*.page_name
          github.event.commits.*.message github.event.commits.*.author.email github.event.commits.*.author.name
          github.event.head_commit.message github.event.head_commit.author.email github.event.head_commit.author.name
          github.event.workflow_run.head_branch github.event.workflow_run.display_title
          github.event.workflow_run.head_commit.message
          github.event.workflow_run.head_commit.author.email github.event.workflow_run.head_commit.author.name
        ].map do |path|
          pattern = Regexp.escape(path).gsub('\.\*\.') { '(?:\.\*|\[[^\]]*\])\.' }
          Regexp.new("(?<![\\w.-])#{pattern}(?![\\w-])")
        end.freeze

        private

        def investigate_workflow(document)
          scripts(document).each do |script|
            range = document.range(script)
            range.source.scan(EXPRESSION) { report(range, Regexp.last_match) }
          end
        end

        def scripts(document)
          document.run_scripts + github_scripts(document)
        end

        def github_scripts(document)
          document.all_steps.filter_map do |step|
            next unless document.scalar_text(document.value(step, 'uses'))&.start_with?('actions/github-script@')

            document.scalar_node(document.value(document.value(step, 'with'), 'script'))
          end
        end

        def report(range, match)
          path = UNTRUSTED.filter_map { |pattern| match[1][pattern] }.first
          return unless path

          start = range.begin_pos + match.begin(0)
          add_offense(range.with(begin_pos: start, end_pos: start + match[0].length), message: format(MSG, path: path))
        end
      end
    end
  end
end
