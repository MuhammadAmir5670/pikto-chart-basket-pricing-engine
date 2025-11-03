# frozen_string_literal: true

require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

# Example: bundle exec rake lint
desc 'Run rubocop'
task :lint do
  sh 'bundle exec rubocop'
end

# Example: bundle exec rake 'demo[B01 G01]' or bundle exec rake demo
desc 'Run demo'
task :demo, [:product_codes] do |_t, args|
  ruby "scripts/demo.rb #{args.product_codes}"
end

task default: %i[lint spec]
