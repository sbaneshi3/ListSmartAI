# Firestore Migration: Update userId from "current_user_id" to "dev_user"

## Option 1: Using Firebase Console (Easiest)

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Go to Firestore Database
4. For each collection below, follow these steps:

### Collections to Update:
- `groceryLists`
- `shoppingSessions`
- `priceHistory`
- `stores`
- `favoriteRecipes`

### Steps for Each Collection:

1. Click on the collection name
2. Click "Start Collection" or view existing documents
3. For each document with `userId: "current_user_id"`:
   - Click on the document
   - Find the `userId` field
   - Click the edit icon (pencil)
   - Change the value from `"current_user_id"` to `"dev_user"`
   - Click "Update"

## Option 2: Using Cloud Functions (Automated)

If you have many documents, you can use the Firebase CLI:

1. Install Firebase CLI:
```bash
npm install -g firebase-tools
```

2. Login to Firebase:
```bash
firebase login
```

3. Navigate to your project directory:
```bash
cd "/Users/shaileshbaneshi/Documents/Cursor Fun/ListSmartAI"
```

4. Run the migration script:
```bash
node migrate_userid.js
```

Note: You'll need to download your service account key from Firebase Console first.

## Option 3: Using Firestore Rules (Temporary Workaround)

Update your Firestore rules to allow both userIds temporarily:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null || 
                          (resource != null && (resource.data.userId == "dev_user" || resource.data.userId == "current_user_id")) ||
                          (request.resource != null && (request.resource.data.userId == "dev_user" || request.resource.data.userId == "current_user_id"));
    }
  }
}
```

Then gradually migrate documents manually.

## Verification

After migration, verify by:

1. Opening your app
2. Check logs for: `[GroceryListViewModel] Loading lists for userId: dev_user`
3. Verify lists appear correctly
4. Check that sessions and price history work

## Rollback

If something goes wrong, you can rollback by changing "dev_user" back to "current_user_id" in the same way.
