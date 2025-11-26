# Family Sharing Manual Testing Guide

## Quick Start Testing

### Prerequisites
- Two iOS simulators or devices
- ListSmartAI app installed
- Debug mode enabled (for easier testing)

### Step-by-Step Testing Process

## Phase 1: Setup and Household Creation

### Step 1: Launch App on Device 1 (Alice)
1. Open ListSmartAI
2. Navigate to **Settings** → **Family Sharing**
3. You should see "No Family Group" screen
4. Tap **"Create Family Group"**
5. Enter family name: `Smith Family`
6. Tap **"Create Group"**
7. **Expected**: Success message, invite code displayed
8. **Note the invite code** (e.g., "SMITH123")

### Step 2: Launch App on Device 2 (Bob)
1. Open ListSmartAI
2. Navigate to **Settings** → **Family Sharing**
3. Tap **"Join Family Group"**
4. Enter the invite code from Step 1
5. Tap **"Join Group"**
6. **Expected**: Success message, family name displayed

### Step 3: Verify Household Setup
**On Alice's Device:**
- Go to Family Sharing settings
- Verify "Smith Family" is displayed
- Check that Alice's role shows "Owner"
- Verify Bob appears in family members list

**On Bob's Device:**
- Go to Family Sharing settings
- Verify "Smith Family" is displayed
- Check that Bob's role shows "Member"
- Verify Alice appears in family members list

## Phase 2: List Sharing Testing

### Step 4: Create Shared Grocery List (Alice)
1. On Alice's device, go to **Lists** tab
2. Tap **"+"** to add new list
3. Select **"Grocery List"**
4. Enter list name: `Weekly Groceries`
5. **Toggle "Share with Family" ON**
6. Select a store (e.g., "Whole Foods")
7. Tap **"Create List"**
8. **Expected**: List created successfully

### Step 5: Verify List Sharing (Bob)
1. On Bob's device, go to **Lists** tab
2. **Expected**: "Weekly Groceries" list appears
3. Tap on the list to open it
4. **Expected**: List opens successfully, shows store info

### Step 6: Create Shared General List (Alice)
1. On Alice's device, go to **Lists** tab
2. Tap **"+"** to add new list
3. Select **"General List"**
4. Enter list name: `Household Tasks`
5. **Toggle "Share with Family" ON**
6. Tap **"Create List"**
7. **Expected**: List created successfully

### Step 7: Verify General List Sharing (Bob)
1. On Bob's device, go to **Lists** tab
2. **Expected**: "Household Tasks" list appears
3. Tap on the list to open it
4. **Expected**: List opens successfully

## Phase 3: Item Management and Sync

### Step 8: Add Items (Alice)
1. On Alice's device, open "Weekly Groceries" list
2. Add these items:
   - Milk (2 Gallons)
   - Bread (1 Loaf)
   - Eggs (12 Count)
3. **Expected**: Items appear in Alice's list

### Step 9: Verify Item Sync (Bob)
1. On Bob's device, open "Weekly Groceries" list
2. **Expected**: Alice's items appear in Bob's list
3. Add these items:
   - Apples (6 Count)
   - Bananas (1 Bunch)
4. **Expected**: Bob's items appear in the list

### Step 10: Verify Cross-Device Sync (Alice)
1. On Alice's device, refresh "Weekly Groceries" list
2. **Expected**: Bob's items (Apples, Bananas) appear
3. **Expected**: All 5 items visible with correct quantities

## Phase 4: Permission Testing

### Step 11: Test Owner Permissions (Alice)
1. On Alice's device, open any shared list
2. Try to:
   - Add items ✅ (Should work)
   - Edit items ✅ (Should work)
   - Delete items ✅ (Should work)
   - Change sharing settings ✅ (Should work)

### Step 12: Test Member Permissions (Bob)
1. On Bob's device, open any shared list
2. Try to:
   - Add items ✅ (Should work)
   - Edit items ✅ (Should work)
   - Delete items ✅ (Should work)
   - Change sharing settings ❌ (May be restricted)

## Phase 5: Sharing Level Management

### Step 13: Change Sharing Level (Alice)
1. On Alice's device, open list sharing settings
2. Change from "Family" to "Private"
3. **Expected**: List disappears from Bob's device
4. Change back to "Family"
5. **Expected**: List reappears on Bob's device

## Phase 6: Error Handling Testing

### Step 14: Test Invalid Invite Code
1. On a third device (or reset Bob's app)
2. Try to join with invalid code: "INVALID"
3. **Expected**: Error message displayed
4. Try with empty code
5. **Expected**: Join button disabled

### Step 15: Test Network Issues
1. Disable network on one device
2. Try to add items to shared list
3. **Expected**: Graceful handling, items saved locally
4. Re-enable network
5. **Expected**: Items sync when network restored

## Debug Information

### Console Logs to Watch
Look for these log messages in Xcode console:

```
[AuthService] Storing household 'Smith Family' with invite code: SMITH123
[AuthService] Found existing household: Smith Family
[FamilySharingService] Sharing list with household
[GroceryListViewModel] List created with sharing level: household
```

### UserDefaults Debug (if needed)
You can check debug household storage:
```swift
// In Xcode debugger or console
po AuthenticationService.debugHouseholds
```

## Success Criteria Checklist

### ✅ Household Management
- [ ] Alice can create household
- [ ] Bob can join with invite code
- [ ] Both users see each other in family members
- [ ] Invite code is unique and valid

### ✅ List Sharing
- [ ] Lists created with "Share with Family" appear on both devices
- [ ] Both grocery and general lists can be shared
- [ ] Sharing level is set to "household"

### ✅ Real-time Sync
- [ ] Items added by Alice appear on Bob's device
- [ ] Items added by Bob appear on Alice's device
- [ ] Changes sync within 2-3 seconds
- [ ] No data loss during sync

### ✅ Permissions
- [ ] Owner can perform all actions
- [ ] Member can add/edit items
- [ ] Permission restrictions work correctly

### ✅ Error Handling
- [ ] Invalid invite codes show appropriate errors
- [ ] Network issues handled gracefully
- [ ] App doesn't crash during testing

## Troubleshooting

### Common Issues and Solutions

**Issue**: Invite code not working
- **Solution**: Check console logs for household creation
- **Debug**: Verify `debugHouseholds` in UserDefaults

**Issue**: Lists not syncing
- **Solution**: Check network connectivity
- **Debug**: Look for Firestore connection errors

**Issue**: Permission errors
- **Solution**: Verify user roles and household membership
- **Debug**: Check `currentUser.householdRole`

**Issue**: App crashes
- **Solution**: Check console logs for error details
- **Debug**: Look for nil pointer exceptions

### Debug Commands
```swift
// Check current user
print(authService.currentUser)

// Check current household
print(authService.currentHousehold)

// Check debug households
print(AuthenticationService.debugHouseholds)
```

## Test Data

### Sample Household
- **Name**: Smith Family
- **Invite Code**: SMITH123 (generated)
- **Owner**: Alice
- **Member**: Bob

### Sample Lists
- **Weekly Groceries** (Grocery List, Shared)
- **Household Tasks** (General List, Shared)

### Sample Items
- **Grocery**: Milk (2 Gallons), Bread (1 Loaf), Eggs (12 Count), Apples (6 Count), Bananas (1 Bunch)
- **General**: Clean kitchen, Take out trash, Water plants

## Performance Expectations

- **Sync Latency**: < 2 seconds
- **App Responsiveness**: Smooth UI, no freezing
- **Memory Usage**: Stable, no memory leaks
- **Battery Impact**: Minimal during normal usage

## Test Completion

Once all tests pass:
1. ✅ Family sharing feature is working correctly
2. ✅ Real-time synchronization is functional
3. ✅ Permission system is working
4. ✅ Error handling is robust
5. ✅ User experience is smooth

**Congratulations!** Your family sharing feature is ready for production use.
