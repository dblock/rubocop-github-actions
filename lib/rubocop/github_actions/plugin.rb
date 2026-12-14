# frozen_string_literal: true

module RuboCop
  module GitHubActions
    class Plugin < LintRoller::Plugin
      def about
        LintRoller::About.new(
          name: 'rubocop-github-actions', version: VERSION,
          homepage: 'https://github.com/dblock/rubocop-github-actions',
          description: 'Policy and style cops for GitHub Actions workflows.'
        )
      end

      def supported?(context)
        context.engine == :rubocop
      end

      def rules(_context)
        LintRoller::Rules.new(
          type: :path, config_format: :rubocop,
          value: Pathname.new(File.expand_path('../../../config/default.yml', __dir__))
        )
      end
    end
  end
end
