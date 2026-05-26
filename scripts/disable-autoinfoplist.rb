#!/usr/bin/env ruby
# Switches the erudo target from Xcode-auto-generated Info.plist to a manual
# Info.plist file at erudo/Info.plist. Necessary because Google Sign-In needs
# CFBundleURLTypes (array of dicts), which can't be expressed via
# INFOPLIST_KEY_* build settings.
#
# Idempotent.

require 'xcodeproj'

PROJECT_PATH = File.expand_path('../erudo/erudo.xcodeproj', __dir__)
TARGET_NAME  = 'erudo'

project = Xcodeproj::Project.open(PROJECT_PATH)
target = project.targets.find { |t| t.name == TARGET_NAME }
abort "Target '#{TARGET_NAME}' not found" unless target

target.build_configurations.each do |config|
  config.build_settings['GENERATE_INFOPLIST_FILE'] = 'NO'
  config.build_settings['INFOPLIST_FILE'] = 'erudo/Info.plist'
  puts "[#{config.name}] GENERATE_INFOPLIST_FILE=NO, INFOPLIST_FILE=erudo/Info.plist"
end

project.save
puts "Saved #{PROJECT_PATH}"
