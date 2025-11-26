#!/bin/bash

# Family Sharing Test Runner
# This script runs the automated family sharing tests

echo "🧪 Family Sharing Test Runner"
echo "=============================="

# Check if Swift is available
if ! command -v swift &> /dev/null; then
    echo "❌ Swift not found. Please install Xcode command line tools."
    exit 1
fi

# Check if test script exists
if [ ! -f "family_sharing_test_script.swift" ]; then
    echo "❌ Test script not found. Please ensure family_sharing_test_script.swift exists."
    exit 1
fi

echo "🚀 Running Family Sharing Tests..."
echo ""

# Run the test script
swift family_sharing_test_script.swift

echo ""
echo "📊 Test execution completed!"
echo ""
echo "Next steps:"
echo "1. Review the test results above"
echo "2. Follow the manual testing guide for device testing"
echo "3. Check console logs in Xcode for detailed debugging"
echo ""
echo "For manual testing, see: family_sharing_manual_test_guide.md"
echo "For detailed test plan, see: family_sharing_test_plan.md"
