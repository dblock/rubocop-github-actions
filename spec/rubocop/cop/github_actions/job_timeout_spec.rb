# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::JobTimeout do
  def offenses(yaml)
    offenses_for(described_class, yaml)
  end

  it 'accepts jobs with a timeout' do
    expect(offenses(<<~YAML)).to be_empty
      on: push
      jobs:
        test:
          timeout-minutes: 10
          runs-on: ubuntu-latest
    YAML
  end

  it 'accepts jobs that call a reusable workflow' do
    expect(offenses(<<~YAML)).to be_empty
      on: push
      jobs:
        release:
          uses: example/repo/.github/workflows/release.yml@v1
    YAML
  end

  it 'reports a job without a timeout at its key' do
    result = offenses(<<~YAML)
      on: push
      jobs:
        test:
          timeout-minutes: 5
        lint:
          runs-on: ubuntu-latest
    YAML
    expect(result.map { |offense| [offense.line, offense.column, offense.location.source] }).to eq([[5, 2, 'lint']])
    expect(result.first.message).to eq('Set `timeout-minutes` on this job.')
  end
end
