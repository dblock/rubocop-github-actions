# frozen_string_literal: true

module RuboCop
  module GitHubActions
    # Makes RuboCop discover and read workflow files, which are hidden and not Ruby.
    module Runner
      private

      def get_processed_source(file, *arguments, **keywords)
        configuration = @config_store.for_file(file)
        return super unless FileTypes.workflow?(configuration, file)

        source = keywords[:source] ? RuboCop::Util.emulate_write_read_cycle(keywords[:source]) : workflow_source(file)
        workflow_processed_source(source, file, configuration)
      end

      def workflow_processed_source(source, file, configuration)
        processed = ProcessedSource.new(
          source, configuration.target_ruby_version, file,
          parser_engine: configuration.parser_engine, github_actions: true
        )
        processed.config = configuration
        processed.registry = mobilized_cop_classes(configuration)
        processed
      end

      def workflow_source(file)
        @options[:stdin] || File.binread(file)
      rescue Errno::ENOENT
        raise RuboCop::Error, "No such file or directory: #{file}"
      end
    end

    module TargetFinder
      private

      def ruby_file?(file, ...)
        super || FileTypes.workflow?(@config_store.for_file(file), file)
      end

      def to_inspect?(file, *arguments)
        base_dir_config = arguments.last
        super || (FileTypes.workflow?(base_dir_config, file) && !base_dir_config.file_to_exclude?(file))
      end
    end
  end
end

RuboCop::Runner.prepend(RuboCop::GitHubActions::Runner)
RuboCop::TargetFinder.prepend(RuboCop::GitHubActions::TargetFinder)
