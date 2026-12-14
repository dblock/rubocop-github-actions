# frozen_string_literal: true

RSpec.describe RuboCop::Cop::GitHubActions::InvalidCron do
  def offenses(*crons)
    schedule = crons.map { |cron| "    - cron: '#{cron}'\n" }.join
    offenses_for(described_class, "on:\n  schedule:\n#{schedule}jobs:\n  a: {}\n").map { |o| [o.line, o.message] }
  end

  it 'accepts valid expressions, with lists, ranges, steps, and names' do
    expect(offenses('0 0 * * *', '*/15 0-6 1,15 * 1-5', '5 4 * JAN-MAR MON,WED', '0 0/6 * * SUN', '0 0 31 12 6')).to be_empty
  end

  it 'reports the wrong number of fields' do
    expect(offenses('0 0 * *')).to eq([[3, 'Invalid cron expression `0 0 * *`: expected five fields.']])
  end

  it 'reports the first invalid field by name' do
    expect(offenses('60 0 * * *', '0 24 * * *', '0 0 0 * *', '0 0 * 13 *', '0 0 * * 7', '0 0 * XYZ *', '*/0 0 * * *', '5-1 0 * * *', 'a 0 * * *', '1,,2 0 * * *').map(&:last)).to eq(
      ['Invalid cron expression `60 0 * * *`: invalid minute `60`.', 'Invalid cron expression `0 24 * * *`: invalid hour `24`.',
       'Invalid cron expression `0 0 0 * *`: invalid day of the month `0`.', 'Invalid cron expression `0 0 * 13 *`: invalid month `13`.',
       'Invalid cron expression `0 0 * * 7`: invalid day of the week `7`.', 'Invalid cron expression `0 0 * XYZ *`: invalid month `XYZ`.',
       'Invalid cron expression `*/0 0 * * *`: invalid minute `*/0`.', 'Invalid cron expression `5-1 0 * * *`: invalid minute `5-1`.',
       'Invalid cron expression `a 0 * * *`: invalid minute `a`.', 'Invalid cron expression `1,,2 0 * * *`: invalid minute `1,,2`.']
    )
  end

  it 'ignores workflows without a schedule list, and entries without a cron' do
    expect(offenses_for(described_class, "on: push\njobs:\n  a: {}\n")).to be_empty
    expect(offenses_for(described_class, "on:\n  schedule: x\njobs:\n  a: {}\n")).to be_empty
    expect(offenses_for(described_class, "on:\n  schedule:\n    - other: x\njobs:\n  a: {}\n")).to be_empty
  end
end
