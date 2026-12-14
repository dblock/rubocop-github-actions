# frozen_string_literal: true

module RuboCop
  module GitHubActions
    # Decides which files are workflows, using the `GitHubActions` department `Include` patterns.
    module FileTypes
      DEFAULT_INCLUDE = %w[**/.github/workflows/*.yml **/.github/workflows/*.yaml].freeze

      @matchers = {}.compare_by_identity

      def self.workflow?(config, path)
        return false if path.nil? || path == RuboCop::AST::ProcessedSource::STRING_SOURCE_NAME

        matcher(config).file_to_include?(path.to_s)
      end

      def self.matcher(config)
        @matchers[config] ||= begin
          patterns = config.for_department('GitHubActions')['Include'] || DEFAULT_INCLUDE
          RuboCop::Config.new({ 'AllCops' => { 'Include' => patterns } }, config.loaded_path)
        end
      end
      private_class_method :matcher
    end
  end
end
