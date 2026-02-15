#!/bin/bash

# Test Runner Script for Flutter App
# This script runs the test suite with proper setup

echo "🧪 Running Flutter Test Suite"
echo "================================"

cd /Users/shivamtripathi/code/demo/idmov2/app

echo "📦 Installing dependencies..."
flutter pub get

echo "🔧 Generating mocks..."
flutter pub run build_runner build --delete-conflicting-outputs

echo "🧪 Running unit tests..."
flutter test test/features/conversation/create_session_usecase_test.dart -v

echo "🎭 Running widget tests..."
flutter test test/features/conversation/chat_page_test.dart -v

echo "✅ Test run complete!"