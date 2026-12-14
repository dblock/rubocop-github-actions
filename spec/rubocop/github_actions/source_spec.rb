# frozen_string_literal: true

RSpec.describe RuboCop::GitHubActions::Source do
  it 'keeps Ruby sources valid and untouched' do
    source = RuboCop::ProcessedSource.new("puts 'hi'\n", 3.3, 'app.rb')
    expect([source.github_actions?, source.valid_syntax?, source.github_actions_document]).to eq([false, true, nil])
  end

  it 'holds a workflow as the original text, not as Ruby' do
    source = processed_workflow("on: push\njobs: {}\n")
    expect([source.github_actions?, source.valid_syntax?, source.buffer.source, source.ast]).to eq([true, false, "on: push\njobs: {}\n", nil])
  end

  it 'finds rubocop directives in YAML comments but not other comments or text' do
    source = processed_workflow(<<~YAML)
      # rubocop:disable GitHubActions/JobTimeout
      name: Test # a comment
      run: echo "# rubocop:disable Foo"
      jobs: {} # rubocop:enable GitHubActions/JobTimeout
    YAML
    expect(source.comments.map(&:text)).to eq(['# rubocop:disable GitHubActions/JobTimeout', '# rubocop:enable GitHubActions/JobTimeout'])
  end

  it 'reports lines with content, not comment-only lines, as code' do
    source = processed_workflow("# comment\non: push # trailing\n\njobs: {}\n")
    expect(source.tokens.map(&:line)).to eq([2, 4])
  end

  it 'builds sources passed by the runner, such as after a correction' do
    store = instance_double(RuboCop::ConfigStore, for_file: RuboCop::ConfigLoader.default_configuration)
    runner = RuboCop::Runner.new({}, store)
    processed = runner.send(:get_processed_source, '.github/workflows/test.yml', source: "on: push\njobs: {}\n")
    expect(processed.github_actions?).to be(true)
  end
end
