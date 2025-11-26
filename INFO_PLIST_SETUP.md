# Info.plist Configuration Required

## Biometric Authentication (Face ID / Touch ID)

Add the following key to your `Info.plist` file to enable biometric authentication:

### Face ID Usage Description
**Key:** `NSFaceIDUsageDescription`  
**Type:** String  
**Value:** `"ListSmartAI uses Face ID to securely unlock the app and protect your shopping lists"`

### How to Add:
1. Open your Xcode project
2. Select the `Info.plist` file in the Project Navigator
3. Right-click in the editor and select "Add Row"
4. Enter `NSFaceIDUsageDescription` as the key
5. Enter the description as the value

Alternatively, add this to your Info.plist XML:

```xml
<key>NSFaceIDUsageDescription</key>
<string>ListSmartAI uses Face ID to securely unlock the app and protect your shopping lists</string>
```

## Existing Permissions (Already Configured)

Your app should already have these permissions configured:

### Microphone Access
```xml
<key>NSMicrophoneUsageDescription</key>
<string>ListSmartAI uses your microphone to add items to your shopping list using voice commands</string>
```

### Speech Recognition
```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>ListSmartAI uses speech recognition to convert your voice to text for adding items</string>
```

### Camera Access (if using barcode scanning)
```xml
<key>NSCameraUsageDescription</key>
<string>ListSmartAI uses your camera to scan barcodes and product labels</string>
```

### Location Access (if using store distance features)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>ListSmartAI uses your location to find nearby stores and show distance information</string>
```

## Notes

- **Face ID** permission is required for devices with Face ID (iPhone X and later)
- **Touch ID** does not require a separate permission - it uses the same LocalAuthentication framework
- The app will automatically detect which biometric method is available on the device
- Users can still use passcode as a fallback if biometric authentication fails

## Testing

- Test on a device with Face ID (iPhone X or later)
- Test on a device with Touch ID (iPhone 8 or earlier)
- Test on a device with neither (should fall back to passcode only)
- Test with biometrics disabled in Settings
- Test with biometrics locked out (too many failed attempts)
