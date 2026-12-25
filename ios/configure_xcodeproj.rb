#!/usr/bin/env ruby
# frozen_string_literal: true

# Adds the Rip-Cord widget extension and iOS target settings to Runner.xcodeproj.
# Safe to re-run: existing widget target files are left in place.

require 'xcodeproj'

project_path = File.expand_path('Runner.xcodeproj', __dir__)
project = Xcodeproj::Project.open(project_path)

runner = project.targets.find { |t| t.name == 'Runner' }
raise 'Runner target missing' unless runner

project.build_configurations.each do |config|
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
  config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
end

runner.build_configurations.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.ripcord.rip_cord'
  config.build_settings['INFOPLIST_KEY_CFBundleDisplayName'] = 'Rip-Cord'
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
end

project.targets.find { |t| t.name == 'RunnerTests' }&.build_configurations&.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.ripcord.rip_cord.RunnerTests'
end

runner_group = project.main_group['Runner']
%w[
  ActivationBridge.swift
  ExpectationNudge.swift
  RipCordIntents.swift
].each do |name|
  next if runner_group.files.any? { |f| f.path == name }

  ref = runner_group.new_file(name)
  runner.add_file_references([ref])
end

privacy_name = 'PrivacyInfo.xcprivacy'
unless runner_group.files.any? { |f| f.path == privacy_name }
  privacy_ref = runner_group.new_file(privacy_name)
  runner.add_resources([privacy_ref])
end

widget_target = project.targets.find { |t| t.name == 'RipCordWidget' }
unless widget_target
  widget_target = project.new_target(
    :app_extension,
    'RipCordWidget',
    :ios,
    '16.0'
  )
  widget_target.product_type = 'com.apple.product-type.app-extension'

  widget_group = project.main_group.new_group('RipCordWidget', 'RipCordWidget')
  widget_swift = widget_group.new_file('RipCordWidget.swift')
  widget_group.new_file('Info.plist')
  widget_target.add_file_references([widget_swift])

  widget_group = project.main_group['RipCordWidget']
  widget_xcconfig = widget_group.files.find { |f| f.path == 'Widget.xcconfig' } || widget_group.new_file('Widget.xcconfig')
  widget_target.build_configurations.each do |config|
    config.base_configuration_reference = widget_xcconfig
    config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.ripcord.rip_cord.RipCordWidget'
    config.build_settings['INFOPLIST_FILE'] = 'RipCordWidget/Info.plist'
    config.build_settings['PRODUCT_NAME'] = '$(TARGET_NAME)'
    config.build_settings['SWIFT_VERSION'] = '5.0'
    config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
    config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
    config.build_settings['SKIP_INSTALL'] = 'YES'
    config.build_settings['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
    config.build_settings['CODE_SIGN_STYLE'] = 'Automatic'
    config.build_settings['GENERATE_INFOPLIST_FILE'] = 'NO'
    config.build_settings['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
    config.build_settings['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
    config.build_settings['LD_RUNPATH_SEARCH_PATHS'] = [
      '$(inherited)',
      '@executable_path/Frameworks',
      '@executable_path/../../Frameworks',
    ]
    config.build_settings['CLANG_ENABLE_MODULES'] = 'YES'
  end

  embed_phase = runner.copy_files_build_phases.find { |p| p.name == 'Embed Foundation Extensions' }
  unless embed_phase
    embed_phase = runner.new_copy_files_build_phase('Embed Foundation Extensions')
    embed_phase.dst_subfolder_spec = '13'
  end
  unless embed_phase.files_references.include?(widget_target.product_reference)
    build_file = embed_phase.add_file_reference(widget_target.product_reference)
    build_file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
  end

  runner.add_dependency(widget_target)

  # Keep the extension embed ahead of Flutter's Thin Binary phase.
  thin = runner.build_phases.find { |phase| phase.display_name == 'Thin Binary' }
  if thin && runner.build_phases.include?(embed_phase)
    runner.build_phases.delete(embed_phase)
    runner.build_phases.insert(runner.build_phases.index(thin), embed_phase)
  end
end

project.save
puts 'Updated Runner.xcodeproj for iPhone, widgets, and Rip-Cord bundle IDs.'
