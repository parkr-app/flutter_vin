Pod::Spec.new do |s|
  s.name             = "flutter_vin"
  s.version          = "0.1.0"
  s.summary          = "On-device VIN scanner and decoder for Flutter."
  s.homepage         = "https://vin.parkr.app"
  s.license          = { :type => "MIT", :file => "../LICENSE" }
  s.author           = { "Bileier AS" => "post@parkr.app" }
  s.source           = { :path => "." }
  s.source_files     = "flutter_vin/Sources/flutter_vin/**/*.swift"
  s.frameworks       = "AVFoundation", "UIKit"
  s.dependency "Flutter"
  s.vendored_frameworks = "flutter_vin/Frameworks/VinKit.xcframework"
  s.platform         = :ios, "15.1"
  s.swift_version    = "5.9"
  s.pod_target_xcconfig = { "DEFINES_MODULE" => "YES" }
end
