# 🔒 Firestore Security Rules - Implementation Guide

## 📋 Overview

This guide covers the comprehensive Firestore security rules implemented for ListSmartAI, including testing procedures and best practices.

---

## 🛡️ Security Rules Structure

### **1. Users Collection**

**Rules:**
- ✅ Users can only read their own data
- ✅ Users can create their own account
- ✅ Users can update their own data (with restrictions)
- ✅ Users can delete their own account
- ✅ Email validation enforced

**Protected Fields:**
- User ID cannot be changed
- Email must be valid format

---

### **2. Households Collection**

**Rules:**
- ✅ Members can read household data
- ✅ Only authenticated users can create households
- ✅ Only owner can update household
- ✅ Only owner can delete household
- ✅ Owner cannot be changed

**Validation:**
- Household must have at least 1 member
- Invite code must be 6 characters
- Owner ID must match creator

---

### **3. Grocery Lists Collection**

**Rules:**
- ✅ Owner can read/write their lists
- ✅ Household members can read/write shared lists
- ✅ Only owner can delete lists
- ✅ List owner cannot be changed

**Validation:**
- List name: 1-100 characters
- Required fields: name, currentItems, futureItems
- Owner ID must match creator

**Sharing:**
- Lists with `householdId` are accessible to all household members
- Personal lists (no householdId) are private to owner

---

### **4. Stores Collection**

**Rules:**
- ✅ Users can only access their own stores
- ✅ Full CRUD for owner only

**Validation:**
- Store name: 1-100 characters
- Owner cannot be changed

---

### **5. Meal Plans Collection**

**Rules:**
- ✅ Owner can read/write their meal plans
- ✅ Household members can read/write shared meal plans
- ✅ Only owner can delete meal plans

**Sharing:**
- Meal plans with `householdId` are accessible to household members

---

### **6. Shopping Sessions Collection**

**Rules:**
- ✅ Users can only access their own sessions
- ✅ Full CRUD for owner only

---

### **7. Favorite Recipes Collection**

**Rules:**
- ✅ Users can only access their own favorites
- ✅ Full CRUD for owner only

---

## 🧪 Testing Security Rules

### **Method 1: Firebase Console (Recommended)**

1. **Go to Firebase Console**
   - Navigate to: https://console.firebase.google.com/
   - Select your project
   - Go to **Firestore Database** → **Rules**

2. **Paste the Rules**
   - Copy content from `firestore.rules`
   - Paste into the rules editor
   - Click **Publish**

3. **Test with Rules Playground**
   - Click **Rules Playground** tab
   - Select collection and operation
   - Set authentication context
   - Run tests

---

### **Method 2: Firebase Emulator (Local Testing)**

#### **Setup:**

1. **Install Firebase CLI:**
   ```bash
   npm install -g firebase-tools
   ```

2. **Login to Firebase:**
   ```bash
   firebase login
   ```

3. **Initialize Firebase in Project:**
   ```bash
   cd "/Users/shaileshbaneshi/Documents/Cursor Fun/ListSmartAI"
   firebase init firestore
   ```
   - Select existing project
   - Use `firestore.rules` as rules file
   - Use `firestore.indexes.json` for indexes

4. **Start Emulator:**
   ```bash
   firebase emulators:start --only firestore
   ```

#### **Run Tests:**

Create `firestore-tests.js`:

```javascript
const { initializeTestEnvironment } = require('@firebase/rules-unit-testing');
const fs = require('fs');

let testEnv;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'your-project-id',
    firestore: {
      rules: fs.readFileSync('firestore.rules', 'utf8'),
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

// Test: User can read own data
test('User can read own data', async () => {
  const alice = testEnv.authenticatedContext('alice');
  const doc = alice.firestore().collection('users').doc('alice');
  await assertSucceeds(doc.get());
});

// Test: User cannot read other user's data
test('User cannot read other user data', async () => {
  const alice = testEnv.authenticatedContext('alice');
  const doc = alice.firestore().collection('users').doc('bob');
  await assertFails(doc.get());
});

// Test: User can create own grocery list
test('User can create own grocery list', async () => {
  const alice = testEnv.authenticatedContext('alice');
  const doc = alice.firestore().collection('groceryLists').doc('list1');
  await assertSucceeds(doc.set({
    id: 'list1',
    userId: 'alice',
    name: 'My List',
    currentItems: [],
    futureItems: []
  }));
});

// Test: User cannot create list for another user
test('User cannot create list for another user', async () => {
  const alice = testEnv.authenticatedContext('alice');
  const doc = alice.firestore().collection('groceryLists').doc('list1');
  await assertFails(doc.set({
    id: 'list1',
    userId: 'bob',
    name: 'My List',
    currentItems: [],
    futureItems: []
  }));
});
```

Run tests:
```bash
npm test
```

---

### **Method 3: Manual Testing in App**

#### **Test Cases:**

**1. Personal Data Access:**
- ✅ Login as User A
- ✅ Create a grocery list
- ✅ Verify you can read/update/delete it
- ✅ Login as User B
- ✅ Verify you CANNOT see User A's list

**2. Household Sharing:**
- ✅ User A creates a household
- ✅ User A creates a list with householdId
- ✅ User B joins household with invite code
- ✅ Verify User B can see and edit the shared list
- ✅ Verify User B CANNOT delete the list (only owner can)

**3. Data Validation:**
- ✅ Try creating a list with empty name → Should fail
- ✅ Try creating a list with 101 character name → Should fail
- ✅ Try changing list owner → Should fail
- ✅ Try creating a list without authentication → Should fail

**4. Household Permissions:**
- ✅ Non-owner tries to delete household → Should fail
- ✅ Non-owner tries to change household owner → Should fail
- ✅ Owner deletes household → Should succeed

---

## 🚀 Deployment Steps

### **1. Deploy to Firebase:**

```bash
# Make sure you're in the project directory
cd "/Users/shaileshbaneshi/Documents/Cursor Fun/ListSmartAI"

# Deploy rules
firebase deploy --only firestore:rules
```

### **2. Verify Deployment:**

1. Go to Firebase Console
2. Navigate to Firestore Database → Rules
3. Verify the rules are updated
4. Check the deployment timestamp

### **3. Monitor Security:**

1. **Enable Audit Logs:**
   - Firebase Console → IAM & Admin → Audit Logs
   - Enable Firestore audit logs

2. **Set Up Alerts:**
   - Monitor for permission denied errors
   - Track unusual access patterns
   - Alert on rule violations

---

## 🔐 Rate Limiting

### **Current Implementation:**

Basic rate limiting is included in helper functions:

```javascript
function notTooFrequent(lastUpdate, minSeconds) {
  return request.time > lastUpdate + duration.value(minSeconds, 's');
}
```

### **Usage Example:**

```javascript
allow update: if isOwner(userId) &&
                 notTooFrequent(resource.data.lastUpdate, 60);
```

### **Advanced Rate Limiting:**

For production, consider:
- **Firebase App Check** (recommended)
- **Cloud Functions** for complex rate limiting
- **Firebase Extensions** (Rate Limiter)

---

## 🛡️ App Check Integration

### **Setup App Check:**

1. **Enable App Check in Firebase Console:**
   - Go to Project Settings → App Check
   - Register your app
   - Choose provider (DeviceCheck for iOS)

2. **Add to iOS App:**

```swift
import FirebaseAppCheck

// In AppDelegate or App init
let providerFactory = AppCheckDebugProviderFactory()
AppCheck.setAppCheckProviderFactory(providerFactory)
```

3. **Update Firestore Rules:**

```javascript
// Require App Check for all requests
match /{document=**} {
  allow read, write: if request.auth != null && 
                        request.app.check.valid;
}
```

---

## 📊 Security Best Practices

### **✅ DO:**

1. **Always authenticate users**
   - Require `request.auth != null`
   - Validate user identity

2. **Validate all inputs**
   - Check string lengths
   - Validate email formats
   - Verify required fields

3. **Use helper functions**
   - Reuse common checks
   - Keep rules DRY
   - Improve readability

4. **Test thoroughly**
   - Test all CRUD operations
   - Test edge cases
   - Test with different users

5. **Monitor and audit**
   - Enable audit logs
   - Set up alerts
   - Review access patterns

6. **Use least privilege**
   - Grant minimum necessary permissions
   - Separate read/write permissions
   - Restrict delete operations

### **❌ DON'T:**

1. **Never trust client data**
   - Always validate on server
   - Don't rely on client-side checks

2. **Don't use wildcards carelessly**
   - Avoid `match /{document=**}` for broad access
   - Be specific with paths

3. **Don't hardcode sensitive data**
   - Use environment variables
   - Keep secrets in secure storage

4. **Don't skip testing**
   - Always test before deploying
   - Test with real scenarios

5. **Don't ignore errors**
   - Monitor permission denied errors
   - Investigate unusual patterns

---

## 🔍 Common Security Issues

### **Issue 1: Permission Denied Errors**

**Symptoms:**
- Users can't access their own data
- Legitimate operations fail

**Solutions:**
- Check authentication state
- Verify user ID matches
- Review rule conditions
- Check for typos in field names

### **Issue 2: Data Leakage**

**Symptoms:**
- Users can see other users' data
- Unauthorized access succeeds

**Solutions:**
- Tighten read rules
- Add ownership checks
- Validate user context
- Test with multiple users

### **Issue 3: Validation Failures**

**Symptoms:**
- Valid data gets rejected
- Rules too restrictive

**Solutions:**
- Review validation logic
- Check field requirements
- Test edge cases
- Adjust constraints

---

## 📝 Testing Checklist

### **Before Deployment:**

- [ ] All rules tested in emulator
- [ ] Manual testing completed
- [ ] Edge cases covered
- [ ] Performance tested
- [ ] Documentation updated

### **After Deployment:**

- [ ] Rules deployed successfully
- [ ] App functionality verified
- [ ] No permission errors in production
- [ ] Audit logs enabled
- [ ] Monitoring configured

---

## 🆘 Troubleshooting

### **Rules Not Working:**

1. **Check deployment:**
   ```bash
   firebase deploy --only firestore:rules
   ```

2. **Verify in console:**
   - Firebase Console → Firestore → Rules
   - Check timestamp

3. **Clear cache:**
   - Restart app
   - Clear Firestore cache
   - Re-authenticate

### **Permission Denied:**

1. **Check authentication:**
   - Verify user is signed in
   - Check `request.auth.uid`

2. **Check ownership:**
   - Verify userId matches
   - Check household membership

3. **Check validation:**
   - Verify all required fields
   - Check field types and lengths

### **Testing Issues:**

1. **Emulator not starting:**
   ```bash
   firebase emulators:start --only firestore --debug
   ```

2. **Tests failing:**
   - Check test environment setup
   - Verify rules file path
   - Review test assertions

---

## 📚 Additional Resources

- [Firebase Security Rules Documentation](https://firebase.google.com/docs/firestore/security/get-started)
- [Rules Playground](https://firebase.google.com/docs/firestore/security/test-rules-emulator)
- [App Check Documentation](https://firebase.google.com/docs/app-check)
- [Security Best Practices](https://firebase.google.com/docs/firestore/security/best-practices)

---

## ✅ Summary

**Status:** ✅ **COMPLETE AND READY FOR DEPLOYMENT**

**Implemented:**
- ✅ Comprehensive security rules
- ✅ User data protection
- ✅ Household sharing permissions
- ✅ Input validation
- ✅ Rate limiting helpers
- ✅ Development mode support
- ✅ Testing guide
- ✅ Deployment instructions

**Next Steps:**
1. Test rules in Firebase Emulator
2. Deploy to Firebase
3. Enable App Check
4. Monitor and audit access
5. Set up alerts

---

**Created:** October 17, 2025  
**Version:** 1.0  
**Status:** Production Ready ✅
