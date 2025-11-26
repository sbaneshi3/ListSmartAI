# Purchase History Debug Guide

**Issue:** Purchase History showing "No Purchase History" even after completing shopping sessions

**Status:** 🔍 **DIAGNOSTIC LOGGING ADDED**

---

## 🐛 Problem Description

When viewing the Purchase History for an item (like "Milk"), the screen shows:
- "No Purchase History"
- "This item hasn't been purchased yet"
- "Complete a shopping session with this item to start tracking its purchase history"

Even though the item was just purchased in a completed shopping session.

---

## 🔍 Diagnostic Logging Added

I've added comprehensive logging to help diagnose the issue. The logs will show exactly what's happening at each step.

### **What to Do Next:**

1. **Complete a new shopping session:**
   - Add an item (e.g., "Milk") to a list
   - Start shopping session
   - Mark the item as purchased with a price
   - End the session

2. **Check Xcode Console for logs:**
   - Look for `[savePriceHistory]` logs
   - Look for `[ItemPurchaseHistorySheet]` logs
   - Look for `[PriceHistoryViewModel]` logs

3. **Share the console output** so we can see exactly where it's failing

---

## 📊 What the Logs Will Tell Us

### **When Saving Price History:**

```
[savePriceHistory] ========================================
[savePriceHistory] Called for item: 'Milk' with price: $3.99
[savePriceHistory] ✓ userId: abc123
[savePriceHistory] ✓ session.storeId: store456
[savePriceHistory] ✓ Proceeding to save: 'Milk' - $3.99
[savePriceHistory] ✅ SUCCESS - Saved to Firestore
[savePriceHistory]   Document ID: xyz789
[savePriceHistory]   Item: 'Milk'
[savePriceHistory]   Price: $3.99
[savePriceHistory]   Store: store456
[savePriceHistory]   Date: 2025-11-11 23:35:00
[savePriceHistory] ========================================
```

**OR if it fails:**

```
[savePriceHistory] ========================================
[savePriceHistory] Called for item: 'Milk' with price: $3.99
[savePriceHistory] ❌ FAILED - No userId or session
[savePriceHistory] userId: nil
[savePriceHistory] session exists: false
[savePriceHistory] ========================================
```

**OR if no store:**

```
[savePriceHistory] ========================================
[savePriceHistory] Called for item: 'Milk' with price: $3.99
[savePriceHistory] ✓ userId: abc123
[savePriceHistory] ✓ session.storeId: 
[savePriceHistory] ❌ SKIPPED - No store associated with session
[savePriceHistory] ========================================
```

---

### **When Loading Purchase History:**

```
[ItemPurchaseHistorySheet] ========================================
[ItemPurchaseHistorySheet] Loading history for item: 'Milk'
[ItemPurchaseHistorySheet] Item ID: item123
[ItemPurchaseHistorySheet] Item price: 3.99
[ItemPurchaseHistorySheet] Item completed: true
[PriceHistoryViewModel] Querying price history for item: 'Milk'
[PriceHistoryViewModel] Query returned 2 documents for 'Milk'
[PriceHistoryViewModel] Parsed history: Milk at store456 for $3.99
[PriceHistoryViewModel] Parsed history: Milk at store789 for $4.49
[ItemPurchaseHistorySheet] Received 2 history records for 'Milk'
[ItemPurchaseHistorySheet] History [0]: Milk - $3.99 at store456 on 2025-11-11
[ItemPurchaseHistorySheet] History [1]: Milk - $4.49 at store789 on 2025-11-10
[ItemPurchaseHistorySheet] ========================================
```

**OR if empty:**

```
[ItemPurchaseHistorySheet] ========================================
[ItemPurchaseHistorySheet] Loading history for item: 'Milk'
[ItemPurchaseHistorySheet] Item ID: item123
[ItemPurchaseHistorySheet] Item price: 3.99
[ItemPurchaseHistorySheet] Item completed: true
[PriceHistoryViewModel] Querying price history for item: 'Milk'
[PriceHistoryViewModel] Query returned 0 documents for 'Milk'
[PriceHistoryViewModel] No price history found for 'Milk'
[ItemPurchaseHistorySheet] Received 0 history records for 'Milk'
[ItemPurchaseHistorySheet] ⚠️ NO HISTORY FOUND - This could mean:
[ItemPurchaseHistorySheet]   1. Item name doesn't match exactly in Firestore
[ItemPurchaseHistorySheet]   2. Price history wasn't saved during session
[ItemPurchaseHistorySheet]   3. Firestore query failed
[ItemPurchaseHistorySheet] ========================================
```

---

## 🔎 Possible Root Causes

### **1. No Store Associated with Session**

**Symptom:**
```
[savePriceHistory] ❌ SKIPPED - No store associated with session
```

**Cause:** The shopping list doesn't have a store selected

**Solution:** 
- Make sure to select a store when creating/editing the list
- Or make store optional and save price history anyway

---

### **2. Session Cleared Before Save**

**Symptom:**
```
[savePriceHistory] ❌ FAILED - No userId or session
[savePriceHistory] session exists: false
```

**Cause:** The session is being cleared before `savePriceHistory` is called

**Solution:**
- Ensure `savePriceHistory` is called BEFORE session is cleared
- Currently it's called in `completeItem()` which should be before `endSession()`

---

### **3. Item Name Mismatch**

**Symptom:**
```
[PriceHistoryViewModel] Query returned 0 documents for 'Milk'
```
But you know you saved "Milk" before

**Cause:** 
- Case sensitivity: "Milk" vs "milk"
- Extra spaces: "Milk " vs "Milk"
- Different spelling

**Solution:**
- Use case-insensitive queries
- Trim whitespace when saving
- Normalize item names

---

### **4. Firestore Permissions**

**Symptom:**
```
[savePriceHistory] ❌ FAILED to save to Firestore
[savePriceHistory] Error: Permission denied
```

**Cause:** Firestore security rules blocking the write

**Solution:**
- Check Firestore security rules
- Ensure user is authenticated
- Verify `priceHistory` collection has write permissions

---

### **5. Timing Issue**

**Symptom:**
- Save logs show success
- Query logs show 0 results
- But only when checked immediately after

**Cause:** Firestore eventual consistency - data not yet replicated

**Solution:**
- Add a small delay before querying
- Use real-time listeners instead of one-time queries
- Show loading state longer

---

## 🛠️ How to Debug

### **Step 1: Run the App in Xcode**
- Open Xcode
- Run the app on simulator
- Open the Console (Cmd+Shift+C)

### **Step 2: Complete a Shopping Session**
1. Create a list with a store selected
2. Add an item (e.g., "Milk")
3. Start shopping session
4. Mark item as purchased with a price
5. End session

### **Step 3: Check Console Logs**
Look for the `[savePriceHistory]` logs:
- ✅ If you see "SUCCESS - Saved to Firestore" → Price history WAS saved
- ❌ If you see "FAILED" or "SKIPPED" → Price history was NOT saved

### **Step 4: View Purchase History**
1. Tap on the item to view details
2. Tap "Purchase History"
3. Check console for `[ItemPurchaseHistorySheet]` logs

### **Step 5: Compare**
- If save succeeded but query returns 0 → Name mismatch or Firestore issue
- If save failed → Check why (no session, no store, etc.)
- If save skipped → Missing store in list

---

## 📋 Checklist for Testing

- [ ] List has a store selected
- [ ] Item has a price when marked as purchased
- [ ] Session is active when item is completed
- [ ] Check console for save success logs
- [ ] Check console for query logs
- [ ] Verify item name matches exactly (case-sensitive)
- [ ] Wait a few seconds before checking history
- [ ] Check Firestore console to verify data was saved

---

## 🔧 Quick Fixes to Try

### **Fix 1: Ensure Store is Selected**

Before starting a session, make sure the list has a store:
1. Edit the list
2. Select a store from the dropdown
3. Save
4. Then start shopping session

---

### **Fix 2: Case-Insensitive Query**

If item names don't match due to case, we can update the query:

```swift
// Current query (case-sensitive)
.whereField("itemName", isEqualTo: itemName)

// Better query (case-insensitive) - requires lowercase field
.whereField("itemNameLowercase", isEqualTo: itemName.lowercased())
```

---

### **Fix 3: Remove Store Requirement**

If you want price history even without a store:

```swift
// Remove this guard:
guard !session.storeId.isEmpty else {
    print("[savePriceHistory] ❌ SKIPPED - No store associated with session")
    return
}

// Replace with:
let storeId = session.storeId.isEmpty ? "no-store" : session.storeId
```

---

## 📊 Expected Behavior

### **Correct Flow:**

1. **User completes item:**
   ```
   [completeItem] Called for: Milk
   [completeItem] Price: $3.99
   [completeItem] Added to purchased items
   ```

2. **Price history saved:**
   ```
   [savePriceHistory] ✅ SUCCESS - Saved to Firestore
   [savePriceHistory]   Item: 'Milk'
   [savePriceHistory]   Price: $3.99
   ```

3. **User views history:**
   ```
   [ItemPurchaseHistorySheet] Loading history for item: 'Milk'
   [PriceHistoryViewModel] Query returned 1 documents for 'Milk'
   [ItemPurchaseHistorySheet] Received 1 history records
   ```

4. **UI shows history:**
   - Purchase date
   - Price
   - Store name
   - Location

---

## 🎯 Next Steps

1. **Run the app and complete a session**
2. **Copy ALL console logs** from when you:
   - Mark item as purchased
   - End session
   - View purchase history
3. **Share the logs** so we can see exactly what's happening
4. **Check Firestore Console** to verify if data is actually being saved

---

## 📝 Files Modified

### **SessionViewModel.swift**
- Added detailed logging to `savePriceHistory()`
- Shows success/failure with all details
- Shows why it might skip or fail

### **ItemPurchaseHistorySheet.swift**
- Added detailed logging to `loadPurchaseHistory()`
- Shows query results
- Shows possible causes if empty

### **PriceHistoryViewModel.swift**
- Already has logging for queries
- Shows document count and parsing

---

## ✅ What to Look For

### **Good Signs:**
- ✅ "SUCCESS - Saved to Firestore"
- ✅ "Query returned X documents"
- ✅ "Received X history records"

### **Bad Signs:**
- ❌ "FAILED - No userId or session"
- ❌ "SKIPPED - No store associated"
- ❌ "Query returned 0 documents"
- ❌ "NO HISTORY FOUND"

---

**Next Action:** Run the app, complete a session, and check the console logs! 🔍
