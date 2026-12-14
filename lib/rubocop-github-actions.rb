# frozen_string_literal: true

require 'lint_roller'
require 'psych'
require 'rubocop'

require_relative 'rubocop/github_actions/version'
require_relative 'rubocop/github_actions/file_types'
require_relative 'rubocop/github_actions/events'
require_relative 'rubocop/github_actions/document'
require_relative 'rubocop/github_actions/source'
require_relative 'rubocop/github_actions/runner'
require_relative 'rubocop/github_actions/plugin'
require_relative 'rubocop/cop/github_actions/base'

Dir[File.join(__dir__, 'rubocop/cop/github_actions/*.rb')].each { |path| require path }
