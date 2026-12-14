# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::ExplicitPermissions do
  def offenses(yaml)
    offenses_for(described_class, yaml)
  end

  it 'accepts workflow-level permissions' do
    expect(offenses(<<~YAML)).to be_empty
      on: push
      permissions:
        contents: read
      jobs:
        test:
          runs-on: ubuntu-latest
    YAML
  end

  it 'accepts permissions on every job' do
    expect(offenses(<<~YAML)).to be_empty
      on: push
      jobs:
        a:
          permissions: {}
        b:
          permissions: { contents: read }
    YAML
  end

  it 'reports each job without permissions at its key' do
    result = offenses(<<~YAML)
      on: push
      jobs:
        a:
          permissions: {}
        b:
          runs-on: ubuntu-latest
        c:
          runs-on: ubuntu-latest
    YAML
    expect(result.map { |offense| [offense.line, offense.column, offense.location.source] })
      .to eq([[5, 2, 'b'], [7, 2, 'c']])
    expect(result.first.message).to eq('Set `permissions` on this job or on the workflow.')
  end

  it 'ignores YAML files that are not workflows' do
    expect(offenses("name: config\n")).to be_empty
  end
end
