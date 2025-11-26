#!/bin/bash

# Deploy Firestore Security Rules
# This script deploys the firestore.rules file to Firebase

echo "🔥 Deploying Firestore Security Rules..."
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI is not installed!"
    echo ""
    echo "Install it with:"
    echo "  npm install -g firebase-tools"
    echo ""
    exit 1
fi

# Check if logged in
if ! firebase projects:list &> /dev/null; then
    echo "❌ Not logged in to Firebase!"
    echo ""
    echo "Login with:"
    echo "  firebase login"
    echo ""
    exit 1
fi

# Deploy the rules
echo "📤 Deploying firestore.rules..."
firebase deploy --only firestore:rules

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Firestore rules deployed successfully!"
    echo ""
    echo "📝 Changes made:"
    echo "  - Added priceHistory collection rules"
    echo "  - Read: Any authenticated user (for community price comparison)"
    echo "  - Write: Only authenticated users can add their own price history"
    echo ""
    echo "🎯 Next steps:"
    echo "  1. Test the Purchase History feature in the app"
    echo "  2. Complete a shopping session with prices"
    echo "  3. View Purchase History for an item"
    echo "  4. Should now show price history!"
    echo ""
else
    echo ""
    echo "❌ Failed to deploy Firestore rules"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Make sure you're in the correct directory"
    echo "  2. Check that firestore.rules exists"
    echo "  3. Verify you have permission to deploy"
    echo ""
    exit 1
fi
