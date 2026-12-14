# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::JobNeeds do
  def offenses(yaml)
    offenses_for(described_class, yaml).map { |o| [o.line, o.location.source, o.message] }
  end

  it 'accepts needs that name existing jobs, as text or a list, and jobs without needs' do
    expect(offenses("on: push\njobs:\n  a: {}\n  b:\n    needs: a\n  c:\n    needs: [a, b]\n")).to be_empty
  end

  it 'reports a needs entry that names a missing job, at the entry' do
    expect(offenses("on: push\njobs:\n  a:\n    needs: nope\n  b:\n    needs: [a, gone]\n"))
      .to eq([[4, 'nope', 'Job `nope` does not exist.'], [6, 'gone', 'Job `gone` does not exist.']])
  end

  it 'reports every job in a cycle, including a job that needs itself' do
    yaml = "on: push\njobs:\n  a:\n    needs: b\n  b:\n    needs: a\n  c:\n    needs: c\n  d:\n    needs: a\n"
    expect(offenses(yaml).map { |o| [o[0], o[1], o[2]] })
      .to eq([[3, 'a', 'Job `a` needs itself through a cycle.'], [5, 'b', 'Job `b` needs itself through a cycle.'],
              [7, 'c', 'Job `c` needs itself through a cycle.']])
  end

  it 'does not report a job that only depends on a cycle, and ignores needs that are not text' do
    expect(offenses("on: push\njobs:\n  a:\n    needs: b\n  b:\n    needs: a\n  c:\n    needs: [a, [x]]\n").map(&:first)).to eq([3, 5])
  end
end
