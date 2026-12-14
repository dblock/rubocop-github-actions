# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::InvalidPermissions do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |o| [o.line, o.location.source, o.message] }
  end

  it 'accepts known scopes and values, the shorthands, and an empty mapping' do
    yaml = "on: push\npermissions:\n  contents: read\n  id-token: write\n  issues: none\njobs:\n  a:\n    permissions: read-all\n    steps: []\n  b:\n    permissions: {}\n    steps: []\n  c:\n    steps: []\n"
    expect(offenses(yaml)).to be_empty
  end

  it 'reports an unknown scope at the key, and a bad value at the value' do
    yaml = "on: push\npermissions:\n  content: read\n  contents: readonly\njobs:\n  a:\n    permissions:\n      issues: write\n      pages: yes please\n    steps: []\n"
    expect(offenses(yaml)).to eq(
      [[3, 'content', 'Unknown permission scope `content`.'],
       [4, 'readonly', 'Permission `contents` must be `read`, `write`, or `none`, not `readonly`.'],
       [9, 'yes please', 'Permission `pages` must be `read`, `write`, or `none`, not `yes please`.']]
    )
  end

  it 'reports a shorthand that does not exist, and skips values and keys that are not plain text' do
    expect(offenses("on: push\npermissions: read\njobs:\n  a:\n    steps: []\n")).to eq([[2, 'read', 'Permissions must be `read-all`, `write-all`, or a mapping, not `read`.']])
    expect(offenses("on: push\npermissions:\n  contents: [a]\n  ? [b]\n  : c\njobs:\n  a:\n    steps: []\n")).to be_empty
  end
end
