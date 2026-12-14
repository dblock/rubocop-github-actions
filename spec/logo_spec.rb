# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'
require_relative '../tasks/logo'

RSpec.describe Logo do
  let(:root) { File.expand_path('..', __dir__) }

  def in_project
    Dir.mktmpdir('logo') do |dir|
      FileUtils.mkdir_p(File.join(dir, 'assets'))
      FileUtils.cp(File.join(root, 'assets/rubocop-logo.svg'), File.join(dir, 'assets'))
      yield dir
    end
  end

  it 'combines the unchanged helmet paths with a gear and a play button' do
    svg = described_class.new(root: root).svg
    helmet = File.read(File.join(root, 'assets/rubocop-logo.svg')).scan(/ d="([^"]+)"/).flatten
    expect(helmet.size).to eq(2)
    expect(helmet.all? { |data| svg.include?(%( d="#{data}")) }).to be(true)
    expect(svg).to include('stroke-dasharray', 'fill="#eb1c23"', '<title id="title">rubocop-github-actions logo</title>')
  end

  it 'matches the committed logo' do
    expect(File.read(File.join(root, 'assets/logo.svg'))).to eq(described_class.new(root: root).svg)
  end

  it 'writes the SVG without rendering when asked' do
    in_project do |dir|
      described_class.new(root: dir).write(png: false)
      expect(File.exist?(File.join(dir, 'assets/logo.svg'))).to be(true)
      expect(File.exist?(File.join(dir, 'assets/logo.png'))).to be(false)
    end
  end

  it 'renders a PNG with rsvg-convert' do
    skip 'rsvg-convert is not installed' unless system('which rsvg-convert > /dev/null 2>&1')

    in_project do |dir|
      described_class.new(root: dir).write
      expect(File.binread(File.join(dir, 'assets/logo.png'))[0, 4]).to eq("\x89PNG".b)
    end
  end

  it 'reports a failed render' do
    allow(Open3).to receive(:capture3).and_return(['', 'boom', instance_double(Process::Status, success?: false)])
    in_project do |dir|
      expect { described_class.new(root: dir).write }.to raise_error(/rsvg-convert failed: boom/)
    end
  end
end
