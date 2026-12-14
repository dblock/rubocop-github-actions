# frozen_string_literal: true

require 'bundler/gem_helper'
require 'rspec/core/rake_task'
require 'rubocop/rake_task'
require_relative 'tasks/logo'
require 'ruby-gem-release/changelog'
require 'ruby-gem-release/workflow/ruby_gem'

Bundler::GemHelper.install_tasks

# Releases run through the Release workflow, so nobody can publish around it.
%w[release release:rubygem_push release:source_control_push].each do |name|
  Rake::Task[name].clear
  desc 'Disabled; releases run through GitHub Actions'
  task(name) { abort "#{name} is disabled; releases run through GitHub Actions" }
end

RubyGemRelease::Workflow::RubyGem.new(
  version: RubyGemRelease::Version::RubyConstant.new(path: 'lib/rubocop/github_actions/version.rb', constant: 'VERSION'),
  changelog: RubyGemRelease::Changelog::Intridea.new
).install_tasks
RSpec::Core::RakeTask.new(:spec)
RuboCop::RakeTask.new

desc 'Regenerate assets/logo.svg and assets/logo.png (needs rsvg-convert)'
task(:logo) { Logo.new.write }

desc 'Run the full benchmarks'
task(:bench) { ruby 'benchmark/run.rb' }

namespace :bench do
  desc 'Run the quick benchmark profile'
  task(:quick) do
    ENV['BENCH_QUICK'] = '1'
    ruby 'benchmark/run.rb'
  end
end

task default: %i[spec rubocop]
