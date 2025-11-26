# Family Sharing Test Plan

## Overview
This document outlines comprehensive testing procedures for the family sharing feature in ListSmartAI, including household creation, joining, and list sharing functionality.

## Test Environment Setup

### Prerequisites
- Two iOS simulators or devices
- ListSmartAI app installed on both devices
- Debug mode enabled (for easier testing)
- Network connectivity

### Test Users
- **Alice**: Family group creator/owner
- **Bob**: Family group member

## Test Scenarios

### Scenario 1: Household Creation and Management

#### Test 1.1: Create Family Group
**Objective**: Verify household creation functionality

**Steps**:
1. Launch ListSmartAI on Alice's device
2. Navigate to Settings → Family Sharing
3. Tap "Create Family Group"
4. Enter family name: "Smith Family"
5. Tap "Create Group"
6. Verify success message and invite code generation
7. Note the generated invite code

**Expected Results**:
- Household created successfully
- Invite code generated (format: 6-8 characters)
- Alice's role set to "Owner"
- Family name displayed correctly

#### Test 1.2: Join Family Group
**Objective**: Verify household joining functionality

**Steps**:
1. Launch ListSmartAI on Bob's device
2. Navigate to Settings → Family Sharing
3. Tap "Join Family Group"
4. Enter invite code from Test 1.1
5. Tap "Join Group"
6. Verify successful joining

**Expected Results**:
- Bob successfully joins the household
- Bob's role set to "Member"
- Family name displayed correctly
- Both users can see each other in family members list

### Scenario 2: List Sharing Functionality

#### Test 2.1: Create Shared Grocery List
**Objective**: Verify grocery list creation with family sharing

**Steps**:
1. On Alice's device, go to Lists tab
2. Tap "+" to add new list
3. Select "Grocery List"
4. Enter list name: "Weekly Groceries"
5. Toggle "Share with Family" ON
6. Select a store (e.g., "Whole Foods")
7. Tap "Create List"

**Expected Results**:
- List created successfully
- Sharing level set to "household"
- List appears in Alice's lists
- List appears in Bob's lists

#### Test 2.2: Create Shared General List
**Objective**: Verify general list creation with family sharing

**Steps**:
1. On Alice's device, go to Lists tab
2. Tap "+" to add new list
3. Select "General List"
4. Enter list name: "Household Tasks"
5. Toggle "Share with Family" ON
6. Tap "Create List"

**Expected Results**:
- List created successfully
- Sharing level set to "household"
- List appears in both users' lists

#### Test 2.3: Add Items to Shared List
**Objective**: Verify item addition and synchronization

**Steps**:
1. On Alice's device, open the shared grocery list
2. Add items: "Milk", "Bread", "Eggs"
3. On Bob's device, open the same list
4. Add items: "Apples", "Bananas"
5. Verify items appear on both devices

**Expected Results**:
- Items added by Alice appear on Bob's device
- Items added by Bob appear on Alice's device
- Real-time synchronization works
- Last modified by information updates

### Scenario 3: Permission Testing

#### Test 3.1: Owner Permissions
**Objective**: Verify owner can perform all actions

**Steps**:
1. As Alice (owner), open shared list
2. Add items
3. Edit items
4. Delete items
5. Change sharing settings

**Expected Results**:
- All actions succeed
- Changes sync to Bob's device

#### Test 3.2: Member Permissions
**Objective**: Verify member permissions

**Steps**:
1. As Bob (member), open shared list
2. Add items
3. Edit items
4. Try to delete items
5. Try to change sharing settings

**Expected Results**:
- Add/Edit operations succeed
- Delete/Sharing changes may be restricted based on role
- Changes sync to Alice's device

### Scenario 4: Sharing Level Management

#### Test 4.1: Change Sharing Level
**Objective**: Verify sharing level changes

**Steps**:
1. On Alice's device, open list sharing settings
2. Change from "Family" to "Private"
3. Verify list disappears from Bob's device
4. Change back to "Family"
5. Verify list reappears on Bob's device

**Expected Results**:
- Sharing level changes work correctly
- List visibility updates accordingly
- Real-time sync works

### Scenario 5: Error Handling

#### Test 5.1: Invalid Invite Code
**Objective**: Verify error handling for invalid codes

**Steps**:
1. On Bob's device, try to join with invalid code
2. Try with empty code
3. Try with expired code

**Expected Results**:
- Appropriate error messages displayed
- App doesn't crash
- User can retry with correct code

#### Test 5.2: Network Issues
**Objective**: Verify offline behavior

**Steps**:
1. Disable network on one device
2. Try to create/join household
3. Try to share lists
4. Re-enable network
5. Verify sync occurs

**Expected Results**:
- Graceful handling of network issues
- Sync occurs when network restored

## Debug Information

### Console Logs to Monitor
- `[AuthService]` - Household creation/joining
- `[FamilySharingService]` - List sharing operations
- `[GroceryListViewModel]` - List management
- `[AddListView]` - List creation with sharing

### UserDefaults Keys (Debug Mode)
- `debugHouseholds` - Stores household data
- Check this for persistence across app launches

### Verification Points
1. Household data persists across app restarts
2. Invite codes are unique and valid
3. Real-time synchronization works
4. Permission system functions correctly
5. Error handling is robust

## Test Data

### Sample Households
- Name: "Smith Family", Code: "SMITH123"
- Name: "Johnson Family", Code: "JOHN456"

### Sample Lists
- "Weekly Groceries" (Grocery List)
- "Household Tasks" (General List)
- "Party Planning" (General List)

### Sample Items
- Grocery: Milk, Bread, Eggs, Apples, Bananas
- General: Clean kitchen, Take out trash, Water plants

## Success Criteria

### Functional Requirements
- [ ] Household creation works
- [ ] Household joining works
- [ ] List sharing works
- [ ] Real-time sync works
- [ ] Permission system works
- [ ] Error handling works

### Performance Requirements
- [ ] Sync latency < 2 seconds
- [ ] App doesn't crash during testing
- [ ] Memory usage remains stable

### User Experience Requirements
- [ ] Intuitive UI/UX
- [ ] Clear error messages
- [ ] Smooth animations
- [ ] Responsive interface

## Test Execution

### Manual Testing
1. Follow each test scenario step by step
2. Document any issues or unexpected behavior
3. Take screenshots of important states
4. Note performance metrics

### Automated Testing
1. Run the automated test script
2. Verify all assertions pass
3. Check console output for errors
4. Generate test report

## Troubleshooting

### Common Issues
1. **Invite code not working**: Check debug household registry
2. **Lists not syncing**: Verify network connectivity
3. **Permission errors**: Check user roles and household membership
4. **App crashes**: Check console logs for error details

### Debug Commands
```swift
// Check debug households
print(AuthenticationService.debugHouseholds)

// Check current user
print(authService.currentUser)

// Check current household
print(authService.currentHousehold)
```
