# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::GitHubActions do
  it 'has a semantic version' do
    expect(RuboCop::GitHubActions::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
