# frozen_string_literal: true

require 'fileutils'

module Benchmarks
  # Builds deterministic workflows of any size, with a known mix of offenses, from a seed.
  class Corpus
    ACTIONS = %w[actions/checkout actions/cache actions/upload-artifact coverallsapp/github-action].freeze
    COMMANDS = ['bundle exec rake spec', 'rake build', 'rubocop', 'echo done', 'bundle exec rspec'].freeze

    def initialize(seed: 42)
      @seed = seed
    end

    def workflow(jobs:, index: 0)
      random = Random.new(@seed + index)
      body = (1..jobs).map { |number| job(number, random) }.join
      "name: Workflow #{index}\non: push\nconcurrency:\n  group: workflow-#{index}\njobs:\n#{body}"
    end

    def write(directory, workflows:, jobs:)
      FileUtils.mkdir_p(File.join(directory, '.github/workflows'))
      File.write(File.join(directory, '.rubocop.yml'), config)
      workflows.times do |index|
        File.write(File.join(directory, ".github/workflows/workflow-#{index}.yml"), workflow(jobs: jobs, index: index))
      end
    end

    def config
      cops = RuboCop::Cop::GitHubActions.constants.map { |name| RuboCop::Cop::GitHubActions.const_get(name) }
      names = cops.select { |klass| klass < RuboCop::Cop::GitHubActions::Base }.map(&:cop_name)
      lines = names.map { |name| "#{name}:\n  Enabled: true\n" }.join
      "plugins:\n  - rubocop-github-actions\nAllCops:\n  NewCops: disable\n  SuggestExtensions: false\n#{lines}"
    end

    private

    def job(number, random)
      lines = ["  job_#{number}:\n"]
      lines << "    name: #{random.rand < 0.5 ? 'Run Tests' : 'run tests'}\n"
      lines << "    permissions: { contents: read }\n" if random.rand < 0.5
      lines << "    timeout-minutes: 10\n" if random.rand < 0.5
      lines << "    runs-on: ubuntu-latest\n    steps:\n"
      6.times { lines << step(random) }
      lines.join
    end

    def step(random)
      case random.rand(4)
      when 0 then "      - uses: #{ACTIONS.sample(random: random)}@#{random.rand < 0.5 ? 'v4' : 'a' * 40}\n"
      when 1 then "      - uses: ruby/setup-ruby@#{'b' * 40}\n        with:\n          ruby-version: #{random.rand < 0.5 ? '3.10' : "'4.0'"}\n"
      when 2 then "      - name: Step\n        run: #{COMMANDS.sample(random: random)}\n"
      else "      - run: |\n          #{COMMANDS.sample(random: random)}\n          #{COMMANDS.sample(random: random)}\n"
      end
    end
  end
end
