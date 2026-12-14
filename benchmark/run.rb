# frozen_string_literal: true

require 'benchmark/ips'
require 'stringio'
require 'tmpdir'
require 'bundler/setup'
require 'rubocop-github-actions'
require_relative 'corpus'

module Benchmarks
  # Measures each phase on its own and the whole run through RuboCop, after checking that the results are right.
  class Runner
    QUICK = { sizes: [10, 100], warmup: 0.5, time: 1.5, projects: 5 }.freeze
    FULL = { sizes: [10, 100, 500], warmup: 2, time: 5, projects: 20 }.freeze

    def initialize(profile: ENV['BENCH_QUICK'] ? QUICK : FULL)
      @profile = profile
      @corpus = Corpus.new
      @rows = []
    end

    def run
      puts "Ruby #{RUBY_VERSION}, RuboCop #{RuboCop::Version::STRING}, profile #{@profile == QUICK ? 'quick' : 'full'}"
      @profile[:sizes].each { |jobs| measure_phases(jobs) }
      measure_projects
      report
    end

    private

    def measure_phases(jobs)
      yaml = @corpus.workflow(jobs: jobs)
      expected = offense_count(yaml)
      raise "No offenses for #{jobs} jobs" if expected.zero?

      measure("parse, #{jobs} jobs") { RuboCop::GitHubActions::Document.new(source(yaml).buffer).jobs.size }
      measure("all cops, #{jobs} jobs") { verify(offense_count(yaml), expected) }
    end

    def measure_projects
      Dir.mktmpdir('rubocop-github-actions-bench') do |dir|
        @corpus.write(dir, workflows: @profile[:projects], jobs: 10)
        count = rubocop(dir)
        raise 'No offenses in the project' if count.zero?

        measure("rubocop run, #{@profile[:projects]} workflows of 10 jobs") { verify(rubocop(dir), count) }
      end
      Dir.mktmpdir('rubocop-github-actions-bench') do |dir|
        @corpus.write(dir, workflows: 0, jobs: 0)
        File.write(File.join(dir, 'app.rb'), "# frozen_string_literal: true\n\nputs 'hi'\n")
        measure('rubocop run, plugin loaded, no workflows') { verify(rubocop(dir), 0) }
      end
    end

    def verify(actual, expected)
      raise "Results changed: expected #{expected}, got #{actual}" unless actual == expected
    end

    def measure(label, &block)
      report = Benchmark.ips(quiet: true) do |x|
        x.config(warmup: @profile[:warmup], time: @profile[:time])
        x.report(label, &block)
      end
      stats = report.entries.first.stats
      @rows << [label, stats.central_tendency, stats.error_percentage]
    end

    def report
      table = ['| Phase | Iterations per second | Milliseconds each | Error |', '| --- | ---: | ---: | ---: |']
      @rows.each do |label, ips, error|
        table << format('| %<label>s | %<ips>.1f | %<ms>.2f | ±%<error>.1f%% |', label: label, ips: ips, ms: 1000.0 / ips, error: error)
      end
      puts table
      File.write(ENV['GITHUB_STEP_SUMMARY'], "#{table.join("\n")}\n", mode: 'a') if ENV['GITHUB_STEP_SUMMARY']
    end

    def source(yaml)
      RuboCop::ProcessedSource.new(yaml, 3.3, '.github/workflows/test.yml', github_actions: true)
    end

    def offense_count(yaml)
      processed = source(yaml)
      processed.config = cop_config
      processed.registry = RuboCop::Cop::Registry.global
      cops = cop_classes.map { |klass| klass.new(cop_config) }
      RuboCop::Cop::Commissioner.new(cops).investigate(processed).offenses.size
    end

    def cop_classes
      @cop_classes ||= RuboCop::Cop::GitHubActions.constants.map { |name| RuboCop::Cop::GitHubActions.const_get(name) }
                                                  .select { |klass| klass < RuboCop::Cop::GitHubActions::Base }
    end

    def cop_config
      @cop_config ||= begin
        defaults = YAML.safe_load_file(File.expand_path('../config/default.yml', __dir__))
        settings = cop_classes.to_h { |klass| [klass.cop_name, defaults.fetch(klass.cop_name).merge('Enabled' => true)] }
        RuboCop::Config.new(settings, '.rubocop.yml')
      end
    end

    def rubocop(dir, *arguments)
      output = StringIO.new
      previous = [$stdout, $stderr, RuboCop::ConfigLoader.default_configuration, RuboCop::ConfigFinder.project_root]
      $stdout = $stderr = output
      RuboCop::ConfigLoader.clear_options
      RuboCop::ConfigLoader.default_configuration = nil
      RuboCop::ConfigFinder.project_root = nil
      Dir.chdir(dir) do
        RuboCop::PathUtil.reset_pwd
        RuboCop::CLI.new.run(['--format', 'emacs', '--cache', 'false', *arguments])
      end
      output.string.lines.count { |line| line.include?('GitHubActions/') }
    ensure
      $stdout, $stderr, defaults, root = previous
      RuboCop::ConfigLoader.clear_options
      RuboCop::ConfigLoader.default_configuration = defaults
      RuboCop::ConfigFinder.project_root = root
      RuboCop::PathUtil.reset_pwd
    end
  end
end

Benchmarks::Runner.new.run if $PROGRAM_NAME == __FILE__
