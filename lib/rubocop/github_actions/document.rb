# frozen_string_literal: true

module RuboCop
  module GitHubActions
    # A parsed workflow that maps YAML nodes back to ranges in the original source buffer.
    class Document
      Entry = Struct.new(:key, :value) do
        def name
          key.value if key.is_a?(Psych::Nodes::Scalar)
        end
      end

      attr_reader :buffer, :root

      def initialize(buffer)
        @buffer = buffer
        @line_offsets = line_offsets(buffer.source)
        @root = parse(buffer.source)
      end

      # A workflow is a mapping with a `jobs` mapping. Other YAML files are left alone.
      def workflow?
        mapping?(root) && mapping?(value(root, 'jobs'))
      end

      def entries(mapping)
        return [] unless mapping?(mapping)

        mapping.children.each_slice(2).map { |key, value| Entry.new(key, value) }
      end

      def entry(mapping, name)
        entries(mapping).find { |candidate| candidate.name == name }
      end

      def key?(mapping, name)
        !entry(mapping, name).nil?
      end

      def value(mapping, name)
        entry(mapping, name)&.value
      end

      def jobs
        entries(value(root, 'jobs')).select { |job| mapping?(job.value) }
      end

      def mapping?(node)
        node.is_a?(Psych::Nodes::Mapping)
      end

      def range(node)
        first = offset(node.start_line, node.start_column)
        last = offset(node.end_line, node.end_column)
        Parser::Source::Range.new(buffer, first, [last, first].max)
      end

      private

      def parse(source)
        Psych.parse_stream(source).children.first&.children&.first
      rescue Psych::SyntaxError
        nil
      end

      def offset(line, column)
        (@line_offsets[line] || buffer.source.length) + column
      end

      def line_offsets(source)
        position = 0
        source.each_line.map do |line|
          start = position
          position += line.length
          start
        end
      end
    end
  end
end
