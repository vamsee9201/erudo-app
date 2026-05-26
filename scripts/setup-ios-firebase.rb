#!/usr/bin/env ruby
# Wires Firebase + Google Sign-In Swift Package dependencies into the iOS
# Xcode project (erudo.xcodeproj).
#
# The project uses an Xcode 16+ synchronized root group, so files dropped
# into erudo/erudo/ (like GoogleService-Info.plist) are picked up
# automatically — no PBXFileReference entry needed. We only need to register
# the Swift Package dependencies here.
#
# Idempotent: re-running won't add duplicate references or build files.

require 'xcodeproj'

REPO_ROOT     = File.expand_path('..', __dir__)
PROJECT_PATH  = File.join(REPO_ROOT, 'erudo', 'erudo.xcodeproj')
TARGET_NAME   = 'erudo'

FIREBASE_REPO  = 'https://github.com/firebase/firebase-ios-sdk.git'
FIREBASE_REQ   = { kind: 'upToNextMajorVersion', minimumVersion: '11.0.0' }
FIREBASE_PRODS = %w[FirebaseAuth FirebaseFirestore FirebaseAnalytics]

GS_REPO   = 'https://github.com/google/GoogleSignIn-iOS.git'
GS_REQ    = { kind: 'upToNextMajorVersion', minimumVersion: '8.0.0' }
GS_PRODS  = %w[GoogleSignIn GoogleSignInSwift]

def ensure_swift_package(project, repo_url, requirement)
  existing = project.root_object.package_references.find do |ref|
    ref.respond_to?(:repositoryURL) && ref.repositoryURL == repo_url
  end
  if existing
    existing.requirement = requirement
    return existing
  end
  ref = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
  ref.repositoryURL = repo_url
  ref.requirement = requirement
  project.root_object.package_references << ref
  ref
end

def ensure_package_product(project, target, package_ref, product_name)
  existing = target.package_product_dependencies.find do |dep|
    dep.product_name == product_name && dep.package == package_ref
  end
  return existing if existing

  dep = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  dep.package = package_ref
  dep.product_name = product_name
  target.package_product_dependencies << dep

  frameworks_phase = target.frameworks_build_phase
  build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  build_file.product_ref = dep
  frameworks_phase.files << build_file
  dep
end

project = Xcodeproj::Project.open(PROJECT_PATH)
target = project.targets.find { |t| t.name == TARGET_NAME }
abort "Target '#{TARGET_NAME}' not found in #{PROJECT_PATH}" unless target

fb_pkg = ensure_swift_package(project, FIREBASE_REPO, FIREBASE_REQ)
FIREBASE_PRODS.each do |product|
  ensure_package_product(project, target, fb_pkg, product)
  puts "✔ linked #{product}"
end

gs_pkg = ensure_swift_package(project, GS_REPO, GS_REQ)
GS_PRODS.each do |product|
  ensure_package_product(project, target, gs_pkg, product)
  puts "✔ linked #{product}"
end

project.save
puts "Saved #{PROJECT_PATH}"
