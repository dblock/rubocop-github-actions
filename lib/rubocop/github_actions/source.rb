# frozen_string_literal: true

module RuboCop
  module GitHubActions
    # Lets `RuboCop::ProcessedSource` hold a workflow instead of Ruby code.
    module Source
      DIRECTIVE = /(?<![^\s])#\s*rubocop:[^\n]*?[ \t]*$/

      # RuboCop uses tokens to tell a directive on its own line from one after code.
      Token = Struct.new(:line) do
        def comment?
          false
        end
      end

      module Parsing
        def tokens
          @tokens ||= buffer.source.each_line.with_index(1).filter_map do |text, line|
            Token.new(line) unless text.sub(/(?<![^\s])#.*/m, '').strip.empty?
          end
        end

        private

        def parse(_source, *)
          super('', *)
          @buffer = ::Parser::Source::Buffer.new(path, source: raw_source)
          @comments = directive_comments
          @github_actions_document = nil
        end

        def directive_comments
          buffer.source.to_enum(:scan, DIRECTIVE).map do
            match = Regexp.last_match
            ::Parser::Source::Comment.new(::Parser::Source::Range.new(buffer, match.begin(0), match.end(0)))
          end
        end
      end

      attr_reader :github_actions

      def initialize(source, ruby_version, path = nil, github_actions: false, **)
        @github_actions = github_actions
        extend Parsing if github_actions
        super(source, ruby_version, path, **)
      end

      # Marks the source as not Ruby, so that RuboCop runs only cops that opt in through `on_other_file`.
      def valid_syntax?
        github_actions? ? false : super
      end

      def github_actions?
        github_actions ? true : false
      end

      def github_actions_document
        @github_actions_document ||= Document.new(buffer) if github_actions?
      end
    end
  end
end

RuboCop::ProcessedSource.prepend(RuboCop::GitHubActions::Source)
