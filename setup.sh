#!/bin/bash

# anywear iOS App Setup Script
# This script generates the Xcode project and installs dependencies

set -e

echo "🚀 Setting up anywear iOS App..."

# Check for XcodeGen
if ! command -v xcodegen &> /dev/null; then
    echo "📦 Installing XcodeGen via Homebrew..."
    brew install xcodegen
fi

# Check for CocoaPods
if ! command -v pod &> /dev/null; then
    echo "📦 Installing CocoaPods..."
    sudo gem install cocoapods
fi

# Generate Xcode project
echo "🔧 Generating Xcode project..."
xcodegen generate

# Install pods
echo "📦 Installing CocoaPods dependencies..."
pod install

echo ""
echo "✅ Setup complete!"
echo ""
echo "To open the project:"
echo "  open anywear.xcworkspace"
echo ""
echo "To build from command line:"
echo "  xcodebuild -workspace anywear.xcworkspace -scheme anywear -sdk iphonesimulator build"
