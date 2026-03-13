require 'fastlane/plugin/pgy_email_notify/version'

module Fastlane
  module Plugin
    module PgyEmailNotify
      # Return all .rb files inside the "actions" and "helper" directory
      def self.all_classes
        Dir[File.expand_path('**/{actions,helper}/*.rb', File.dirname(__FILE__))]
      end
    end
  end
end

# Load all actions and helpers
Fastlane::Plugin::PgyEmailNotify.all_classes.each do |file|
  require file
end
