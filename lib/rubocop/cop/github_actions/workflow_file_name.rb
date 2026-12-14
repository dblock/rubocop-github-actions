# frozen_string_literal: true

module RuboCop
  module Cop
    module GitHubActions
      # Checks that the file name matches the workflow name, so `name: Test` lives in `test.yml`.
      class WorkflowFileName < Base
        MSG = 'Name this file `%<expected>s` to match the workflow name.'

        private

        def investigate_workflow(document)
          node = document.value(document.root, 'name')
          name = document.scalar_text(node)
          return if name.nil? || name.include?('${{')

          expected = expected_file_name(name)
          return if File.basename(processed_source.file_path) == expected

          add_offense(document.range(node), message: format(MSG, expected: expected))
        end

        def expected_file_name(name)
          slug = name.downcase.gsub(/[^\p{L}\p{N}]+/, '-').gsub(/\A-|-\z/, '')
          "#{slug}#{File.extname(processed_source.file_path)}"
        end
      end
    end
  end
end
