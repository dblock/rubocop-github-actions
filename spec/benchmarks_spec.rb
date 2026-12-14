# frozen_string_literal: true

require 'stringio'
require_relative '../benchmark/run'

RSpec.describe Benchmarks do
  let(:corpus) { Benchmarks::Corpus.new }

  it 'builds the same workflow from the same seed, and different ones for other seeds or indexes' do
    expect(corpus.workflow(jobs: 5)).to eq(Benchmarks::Corpus.new.workflow(jobs: 5))
    expect(corpus.workflow(jobs: 5)).not_to eq(Benchmarks::Corpus.new(seed: 1).workflow(jobs: 5))
    expect(corpus.workflow(jobs: 5)).not_to eq(corpus.workflow(jobs: 5, index: 1))
  end

  it 'builds workflows of the requested size' do
    expect(corpus.workflow(jobs: 7).scan(/^  job_\d+:/).size).to eq(7)
  end

  it 'runs every phase on a tiny profile and reports a table' do
    profile = { sizes: [3], warmup: 0.01, time: 0.05, projects: 1 }
    runner = Benchmarks::Runner.new(profile: profile)
    expect { runner.run }.to output(/^\| rubocop run, plugin loaded, no workflows/).to_stdout
  end
end
