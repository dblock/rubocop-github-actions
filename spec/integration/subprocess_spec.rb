# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

RSpec.describe 'installed rubocop executable' do
  let(:gemfile) { File.expand_path('../../Gemfile', __dir__) }
  let(:workflow) { "on: push\npermissions: {}\nconcurrency: x\njobs:\n  test:\n    runs-on: ubuntu-latest\n" }

  def rubocop(dir, *arguments, stdin: nil)
    output, status = Open3.capture2e(
      { 'BUNDLE_GEMFILE' => gemfile }, 'bundle', 'exec', 'rubocop', '--format', 'emacs', '--cache', 'false', *arguments,
      chdir: dir, stdin_data: stdin
    )
    [output.gsub("#{File.realpath(dir)}/", ''), status.exitstatus]
  end

  it 'loads the plugin from .rubocop.yml, discovers hidden workflows, and reads standard input' do
    Dir.mktmpdir('rubocop-github-actions') do |dir|
      FileUtils.mkdir_p(File.join(dir, '.github/workflows'))
      File.write(File.join(dir, '.rubocop.yml'), "plugins:\n  - rubocop-github-actions\nAllCops:\n  NewCops: disable\n  SuggestExtensions: false\nGitHubActions/JobTimeout:\n  Enabled: true\n")
      File.write(File.join(dir, '.github/workflows/test.yml'), workflow)

      output, status = rubocop(dir)
      expect([status, output]).to eq([1, ".github/workflows/test.yml:5:3: C: GitHubActions/JobTimeout: Set `timeout-minutes` on this job.\n"])

      stdin_output, stdin_status = rubocop(dir, '--stdin', '.github/workflows/test.yml', stdin: workflow)
      expect([stdin_status, stdin_output]).to include(1, a_string_including('GitHubActions/JobTimeout'))
    end
  end

  it 'loads the plugin from the command line' do
    Dir.mktmpdir('rubocop-github-actions') do |dir|
      FileUtils.mkdir_p(File.join(dir, '.github/workflows'))
      File.write(File.join(dir, '.github/workflows/test.yml'), workflow)

      output, = rubocop(dir, '--plugin', 'rubocop-github-actions', '--only', 'GitHubActions/JobTimeout')
      expect(output).to include('GitHubActions/JobTimeout')
    end
  end
end
