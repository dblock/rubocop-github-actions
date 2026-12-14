# frozen_string_literal: true

RSpec.describe RuboCop::GitHubActions::Document do
  def document(yaml)
    described_class.new(processed_workflow(yaml).buffer)
  end

  let(:workflow) do
    <<~YAML
      name: Test
      on: push
      jobs:
        test:
          runs-on: ubuntu-latest
          steps:
            - run: echo ok
    YAML
  end

  it 'recognizes a workflow by its jobs mapping' do
    expect(document(workflow)).to be_workflow
  end

  it 'does not treat other YAML as a workflow' do
    expect(document("name: Test\n")).not_to be_workflow
    expect(document("- one\n- two\n")).not_to be_workflow
    expect(document("jobs: none\n")).not_to be_workflow
    expect(document('')).not_to be_workflow
  end

  it 'does not raise on invalid YAML' do
    expect(document("jobs: [\n")).not_to be_workflow
  end

  it 'lists jobs, ignoring entries that are not mappings' do
    jobs = document("jobs:\n  a:\n    runs-on: x\n  b: nope\n").jobs
    expect(jobs.map(&:name)).to eq(['a'])
  end

  it 'maps nodes to exact source ranges' do
    doc = document(workflow)
    range = doc.range(doc.entry(doc.root, 'jobs').key)
    expect([range.line, range.column, range.source]).to eq([3, 0, 'jobs'])
  end

  it 'excludes trailing whitespace from the range of block collections' do
    doc = document("jobs:\n  a:\n    runs-on: x\n\n  b: {}\n")
    expect(doc.range(doc.jobs.first.value).source).to eq('runs-on: x')
  end

  it 'maps nodes to character offsets after non-ASCII text' do
    doc = document("name: Déjà vu ✓\non: push\njobs:\n  tëst:\n    runs-on: x\n")
    job = doc.jobs.first
    expect(doc.range(job.key).source).to eq('tëst')
  end

  it 'finds entries and values by name' do
    doc = document(workflow)
    expect(doc.value(doc.root, 'on').value).to eq('push')
    expect(doc.key?(doc.root, 'permissions')).to be(false)
    expect(doc.entries(nil)).to eq([])
  end

  it 'yields every pair of every mapping, in source order' do
    doc = document("on: push\njobs:\n  a:\n    steps:\n      - run: x\n")
    expect(doc.each_entry.map(&:name)).to eq(%w[on jobs a steps run])
    expect(doc.each_entry(nil).to_a).to eq([])
  end

  it 'has no name for a key that is not a scalar' do
    doc = document("? [a, b]\n: c\njobs:\n  x: {}\n")
    expect(doc.entries(doc.root).first.name).to be_nil
  end

  it 'lists the steps of every job and the run scripts as scalars' do
    doc = document("on: push\njobs:\n  a:\n    steps:\n      - run: one\n      - uses: x/y@v1\n      - run: [two]\n  b:\n    steps:\n      - run: three\n")
    expect(doc.all_steps.size).to eq(4)
    expect(doc.run_scripts.map(&:value)).to eq(%w[one three])
  end

  it 'builds the entries of a mapping once' do
    doc = document("on: push\njobs:\n  a: {}\n")
    expect(doc.entries(doc.root)).to equal(doc.entries(doc.root))
    expect(doc.entries(doc.root)).to be_frozen
  end

  it 'lists the events in on, as text, a list, or a mapping' do
    expect(document("on: push\njobs:\n  a: {}\n").events).to eq(%w[push])
    expect(document("on: [push, pull_request]\njobs:\n  a: {}\n").events).to eq(%w[push pull_request])
    expect(document("on:\n  push:\n  ? [x]\n  : y\njobs:\n  a: {}\n").events).to eq(%w[push])
    expect(document("jobs:\n  a: {}\n").events).to eq([])
  end
end
