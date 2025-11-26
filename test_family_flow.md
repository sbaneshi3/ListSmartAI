# Family Sharing Test Flow

## Current Status
- Family sharing toggle is already implemented in AddListView.swift (line 51-52)
- Debug household registry uses UserDefaults for persistence
- Extensive debug logging is in place for household creation and joining

## Test Steps to Verify Family Sharing

### Step 1: Create Family on Alice's Device
1. Open ListSmartAI on Alice's simulator
2. Go to Settings → Family Sharing
3. Click "Create Family Group"
4. Enter family name (e.g., "Smith Family")
5. Click "Create Group"
6. Note the generated invite code

### Step 2: Join Family on Bob's Device
1. Open ListSmartAI on Bob's simulator
2. Go to Settings → Family Sharing
3. Click "Join Family Group"
4. Enter the invite code from Step 1
5. Click "Join Group"
6. Verify family name displays correctly

### Step 3: Create Shared Grocery List
1. On Alice's device, go to Lists tab
2. Click "+" to add new list
3. Enter list name
4. Toggle "Share with Family" ON
5. Select a store (for grocery lists)
6. Click "Create List"

### Step 4: Verify Cross-Device Visibility
1. On Bob's device, go to Lists tab
2. Verify the shared list appears
3. Test adding items to the shared list
4. Verify changes sync to Alice's device

## Debug Information
- Check console logs for household creation/joining
- Verify UserDefaults persistence of debug households
- Monitor real-time sync of shared lists
