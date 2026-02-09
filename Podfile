platform :ios, '16.0'
use_frameworks!

project 'anywear.xcodeproj'

target 'anywear' do
  # Image caching and loading
  pod 'Kingfisher', '~> 7.10'

  # Auto Layout DSL
  pod 'SnapKit', '~> 5.6'
end

target 'anywearTests' do
  inherit! :search_paths
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
    end
  end
end
