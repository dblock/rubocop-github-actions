# frozen_string_literal: true

require 'fileutils'
require 'stringio'
require 'tmpdir'

RSpec.describe 'rubocop command line' do
  let(:config) { "plugins:\n  - rubocop-github-actions\nAllCops:\n  NewCops: disable\n  SuggestExtensions: false\nGitHubActions/JobTimeout:\n  Enabled: true\n" }
  let(:workflow) do
    <<~YAML
      name: Test
      on: push
      permissions:
        contents: read
      concurrency:
        group: test
      jobs:
        test:
          runs-on: ubuntu-latest
          steps:
            - run: echo ok
    YAML
  end

  def project(files)
    Dir.mktmpdir('rubocop-github-actions') do |dir|
      files.each do |name, content|
        FileUtils.mkdir_p(File.dirname(File.join(dir, name)))
        File.write(File.join(dir, name), content)
      end
      yield dir
    end
  end

  def rubocop(dir, *arguments, stdin: nil)
    output = StringIO.new
    previous = [$stdout, $stderr, $stdin, RuboCop::ConfigLoader.default_configuration, RuboCop::ConfigFinder.project_root]
    $stdout = $stderr = output
    $stdin = StringIO.new(stdin.to_s)
    reset_rubocop_state
    status = Dir.chdir(dir) do
      RuboCop::PathUtil.reset_pwd
      RuboCop::CLI.new.run(['--format', 'emacs', '--cache', 'false', *arguments])
    end
    [output.string.gsub("#{File.realpath(dir)}/", '').gsub("#{dir}/", ''), status]
  ensure
    $stdout, $stderr, $stdin, defaults, root = previous
    reset_rubocop_state(defaults, root)
    RuboCop::PathUtil.reset_pwd
  end

  def reset_rubocop_state(defaults = nil, root = nil)
    RuboCop::ConfigLoader.clear_options
    RuboCop::ConfigLoader.default_configuration = defaults
    RuboCop::ConfigFinder.project_root = root
  end

  it 'discovers hidden workflow files and reports offenses at exact positions' do
    project('.rubocop.yml' => config, '.github/workflows/test.yml' => workflow) do |dir|
      output, status = rubocop(dir)
      expect(status).to eq(1)
      expect(output).to include('.github/workflows/test.yml:8:3: C: GitHubActions/JobTimeout: Set `timeout-minutes` on this job.')
      expect(output).not_to include('ExplicitPermissions', 'Concurrency')
    end
  end

  it 'lints an explicit workflow path' do
    project('.rubocop.yml' => config, '.github/workflows/test.yml' => workflow) do |dir|
      output, = rubocop(dir, '.github/workflows/test.yml')
      expect(output).to include('GitHubActions/JobTimeout')
    end
  end

  it 'reports a missing explicit workflow file' do
    project('.rubocop.yml' => config) do |dir|
      output, status = rubocop(dir, '.github/workflows/missing.yml')
      expect(status).to eq(2)
      expect(output).to include('No such file or directory')
    end
  end

  it 'does not inspect excluded workflows' do
    excluded = config.sub('AllCops:', "AllCops:\n  Exclude:\n    - '.github/**/*'")
    project('.rubocop.yml' => excluded, '.github/workflows/test.yml' => workflow) do |dir|
      expect(rubocop(dir)).to eq(['', 0])
    end
  end

  it 'lints workflows from standard input' do
    project('.rubocop.yml' => config) do |dir|
      output, status = rubocop(dir, '--stdin', '.github/workflows/test.yml', stdin: workflow)
      expect(status).to eq(1)
      expect(output).to include('.github/workflows/test.yml:8:3: C: GitHubActions/JobTimeout')
    end
  end

  it 'skips files that are not workflows' do
    project('.rubocop.yml' => config, 'config/settings.yml' => "jobs:\n  a:\n    runs-on: x\n", 'app.rb' => "# frozen_string_literal: true\n") do |dir|
      output, status = rubocop(dir)
      expect(status).to eq(0)
      expect(output).to eq('')
    end
  end

  it 'honors rubocop:disable directives in YAML comments' do
    disabled = workflow.sub("  test:\n", "  # rubocop:disable GitHubActions/JobTimeout\n  test:\n").concat("# rubocop:enable GitHubActions/JobTimeout\n")
    project('.rubocop.yml' => config, '.github/workflows/test.yml' => disabled) do |dir|
      output, status = rubocop(dir)
      expect(status).to eq(0), output
    end
  end

  it 'honors a trailing rubocop:disable directive on the job line' do
    disabled = workflow.sub("  test:\n", "  test: # rubocop:disable GitHubActions/JobTimeout\n")
    project('.rubocop.yml' => config, '.github/workflows/test.yml' => disabled) do |dir|
      output, status = rubocop(dir)
      expect(status).to eq(0), output
    end
  end

  it 'honors custom Include patterns and cop Exclude settings' do
    custom = "#{config}GitHubActions:\n  Include:\n    - 'ci/*.yml'\n".sub("JobTimeout:\n  Enabled: true\n", "JobTimeout:\n  Enabled: true\n  Exclude:\n    - 'ci/skipped.yml'\n")
    project('.rubocop.yml' => custom, 'ci/a.yml' => workflow, 'ci/skipped.yml' => workflow, '.github/workflows/test.yml' => workflow) do |dir|
      output, = rubocop(dir)
      expect(output).to include('ci/a.yml:8:3')
      expect(output).not_to include('skipped.yml', '.github/workflows')
    end
  end

  it 'does not crash on invalid YAML' do
    project('.rubocop.yml' => config, '.github/workflows/test.yml' => "jobs: [\n") do |dir|
      output, status = rubocop(dir)
      expect(status).to eq(0), output
    end
  end
end
