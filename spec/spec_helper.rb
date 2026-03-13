# Add lib directory to LOAD_PATH
$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))

# Mock Fastlane UI before loading the plugin
module Fastlane
  class UI
    class << self
      def message(msg)
        # Mock implementation
      end

      def success(msg)
        # Mock implementation
      end

      def error(msg)
        # Mock implementation
      end

      def important(msg)
        # Mock implementation
      end

      def verbose(msg)
        # Mock implementation
      end
    end
  end
end

# Mock FastlaneCore::ConfigItem
module FastlaneCore
  class ConfigItem
    attr_accessor :key, :description, :optional, :default_value, :type, :sensitive

    def initialize(options = {})
      @key = options[:key]
      @description = options[:description]
      @optional = options.fetch(:optional, true)
      @default_value = options[:default_value]
      @type = options[:type]
      @sensitive = options[:sensitive]
    end
  end
end

# Now load the plugin
require 'fastlane/plugin/pgy_email_notify'

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.filter_run_when_matching :focus

  if config.files_to_run.one?
    config.default_formatter = "doc"
  end

  config.profile_examples = 10
  config.order = :random
  Kernel.srand config.seed
end
