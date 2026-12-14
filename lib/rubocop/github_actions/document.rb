# frozen_string_literal: true

module RuboCop
  module GitHubActions
    # A parsed workflow that maps YAML nodes back to ranges in the original source buffer.
    class Document
      include Events

      Entry = Struct.new(:key, :value) do
        def name
          key.value if key.is_a?(Psych::Nodes::Scalar)
        end
      end

      attr_reader :buffer, :root

      def initialize(buffer)
        @buffer = buffer
        @line_offsets = line_offsets(buffer.source)
        @entries = {}.compare_by_identity
        @root = parse(buffer.source)
      end

      # A workflow is a mapping with a `jobs` mapping. Other YAML files are left alone.
      def workflow?
        mapping?(root) && mapping?(value(root, 'jobs'))
      end

      def entries(mapping)
        return [] unless mapping?(mapping)

        @entries[mapping] ||= mapping.children.each_slice(2).map { |key, value| Entry.new(key, value) }.freeze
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

      # Yields every key and value pair of every mapping below the node, in source order.
      def each_entry(node = root, &block)
        return enum_for(:each_entry, node) unless block

        walk(node, &block)
      end

      # The step mappings of a job, ignoring anything that is not a mapping.
      def steps(job)
        sequence = value(job, 'steps')
        return [] unless sequence?(sequence)

        sequence.children.select { |step| mapping?(step) }
      end

      # The step mappings of every job.
      def all_steps
        jobs.flat_map { |job| steps(job.value) }
      end

      # The scalar nodes of every `run` step key, which hold shell scripts.
      def run_scripts
        all_steps.filter_map { |step| scalar_node(value(step, 'run')) }
      end

      def mapping?(node)
        node.is_a?(Psych::Nodes::Mapping)
      end

      def sequence?(node)
        node.is_a?(Psych::Nodes::Sequence)
      end

      def scalar_node(node)
        node if node.is_a?(Psych::Nodes::Scalar)
      end

      def scalar_text(node)
        node.value if node.is_a?(Psych::Nodes::Scalar)
      end

      def range(node)
        first = offset(node.start_line, node.start_column)
        last = offset(node.end_line, node.end_column)
        # Block collections end where the next token starts, so drop the whitespace that follows their content.
        last -= 1 while last > first && buffer.source[last - 1].match?(/\s/)
        Parser::Source::Range.new(buffer, first, [last, first].max)
      end

      private

      def walk(node, &block)
        if mapping?(node)
          entries(node).each do |entry|
            block.call(entry)
            walk(entry.value, &block)
          end
        elsif sequence?(node)
          node.children.each { |child| walk(child, &block) }
        end
      end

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
