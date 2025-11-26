# Fix iOS 26.1 Simulator Issue

## Problem
Xcode is trying to use iOS 26.1 which doesn't exist. You need to download a valid iOS simulator.

## Solution

### Step 1: Open Simulator Manager
1. In Xcode, go to **Xcode** menu → **Settings** (or press `Cmd+,`)
2. Click on **Platforms** tab
3. You'll see available iOS versions

### Step 2: Download iOS 17.x or 18.x Simulator
1. Look for iOS 17.5, 17.4, or 18.0 in the list
2. Click the **Download** button (cloud icon) next to it
3. Wait for download to complete (can take 5-10 minutes)

### Step 3: Select the Downloaded Simulator
1. Once downloaded, close Settings
2. Click the device selector at the top of Xcode (where it says "SB3 (iOS 26.1 is not installed)")
3. You should now see available simulators like:
   - iPhone 15 Pro (iOS 17.5)
   - iPhone 15 (iOS 17.5)
   - iPhone 14 Pro (iOS 17.5)
4. Select one of these

### Alternative: Use Physical Device
If you have an iPhone connected:
1. Connect your iPhone via USB
2. Trust the computer on your iPhone
3. Select your iPhone from the device selector
4. Run directly on your device

## Quick Command Line Check
To see what simulators you have installed:

```bash
xcrun simctl list devices available
```

## If No Simulators Are Available
Download iOS 17.5 runtime:

1. **Xcode → Settings → Platforms**
2. Click **+** button
3. Select **iOS 17.5** (or latest available)
4. Click **Download**
5. Wait for completion

## Expected Result
After downloading, you should see simulators like:
- iPhone 15 Pro (17.5)
- iPhone 15 (17.5)  
- iPhone 14 Pro (17.5)
- iPhone SE (3rd generation) (17.5)

Then you can build and run the app normally!
