#!/bin/bash

# Firestore Security Rules Setup Script
# This script helps you set up and test Firestore security rules

echo "🔒 ListSmartAI - Firestore Security Rules Setup"
echo "=============================================="
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found"
    echo "📦 Installing Firebase CLI..."
    npm install -g firebase-tools
    echo "✅ Firebase CLI installed"
else
    echo "✅ Firebase CLI found"
fi

# Check if logged in to Firebase
echo ""
echo "🔐 Checking Firebase authentication..."
if ! firebase projects:list &> /dev/null; then
    echo "❌ Not logged in to Firebase"
    echo "🔑 Logging in..."
    firebase login
else
    echo "✅ Already logged in to Firebase"
fi

# Initialize Firebase (if not already done)
echo ""
echo "🚀 Initializing Firebase..."
if [ ! -f "firebase.json" ]; then
    echo "📝 Running firebase init..."
    firebase init firestore
else
    echo "✅ Firebase already initialized"
fi

# Install test dependencies
echo ""
echo "📦 Installing test dependencies..."
npm install

# Deploy rules
echo ""
read -p "🚀 Deploy security rules to Firebase? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "📤 Deploying security rules..."
    firebase deploy --only firestore:rules
    echo "✅ Security rules deployed!"
fi

# Start emulator
echo ""
read -p "🧪 Start Firebase Emulator for testing? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🔥 Starting Firebase Emulator..."
    echo "📝 Emulator will run at: http://localhost:4000"
    echo "📝 Firestore will run at: http://localhost:8080"
    echo ""
    firebase emulators:start --only firestore
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "📚 Next steps:"
echo "  1. Review firestore.rules"
echo "  2. Test rules: npm test"
echo "  3. Deploy rules: firebase deploy --only firestore:rules"
echo "  4. Read FIRESTORE_SECURITY_GUIDE.md for details"
echo ""
