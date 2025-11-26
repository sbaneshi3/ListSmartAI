# 👨‍💻 Developer Setup Guide

## Quick Start

### 1. Clone the Repository
```bash
git clone <repository-url>
cd ListSmartAI
```

### 2. Install Dependencies
```bash
# If using CocoaPods
pod install

# If using Swift Package Manager (SPM)
# Dependencies will be resolved automatically when you open the project
```

### 3. Configure API Keys

#### Copy the Example Config
```bash
cd ListSmartAI/Config
cp Config-Dev-Example.plist Config-Dev.plist
```

#### Edit Config-Dev.plist
Open `Config-Dev.plist` and add your API keys:

```xml
<dict>
    <key>SPOONACULAR_API_KEY</key>
    <string>YOUR_SPOONACULAR_API_KEY</string>
    
    <key>FIREBASE_API_KEY</key>
    <string>YOUR_FIREBASE_API_KEY</string>
</dict>
```

#### Get API Keys:

**Spoonacular API:**
1. Go to [Spoonacular API](https://spoonacular.com/food-api)
2. Sign up for a free account
3. Get your API key from the dashboard
4. Free tier: 150 requests/day

**Firebase:**
1. Project already configured
2. Use existing `GoogleService-Info.plist`
3. Contact team lead for Firebase access

### 4. Open the Project
```bash
# If using CocoaPods
open ListSmartAI.xcworkspace

# If using SPM
open ListSmartAI.xcodeproj
```

### 5. Build and Run
- Select a simulator or device
- Press `Cmd + R` to build and run
- App should launch successfully

---

## ⚠️ Important Notes

### Security:
- **NEVER commit `Config-Dev.plist`** - it contains your personal API keys
- **NEVER commit API keys** in source code
- Use `.gitignore` to exclude sensitive files

### Verification:
Check that `Config-Dev.plist` is gitignored:
```bash
git status
# Should NOT show Config-Dev.plist
```

### Console Logs:
When app launches, you should see:
```
🔑 Using Spoonacular API key from Environment Config (Development)
✅ Remote config loaded successfully
```

---

## 🐛 Troubleshooting

### "API key is missing" Error
- Verify `Config-Dev.plist` exists in `ListSmartAI/Config/`
- Check that keys are not empty or placeholder values
- Rebuild the project (`Cmd + Shift + K`, then `Cmd + B`)

### "Config file not found" Error
- Ensure `Config-Dev.plist` is added to the Xcode project
- Right-click on `Config` folder → Add Files
- Select `Config-Dev.plist`
- Make sure "Copy items if needed" is checked

### Firebase Errors
- Verify `GoogleService-Info.plist` is in the project
- Check Firebase Console for project status
- Ensure you have internet connection

---

## 📚 Additional Resources

- [API Key Management Guide](./API_KEY_MANAGEMENT.md)
- [Production Readiness Checklist](./PRODUCTION_READINESS_CHECKLIST.md)
- [Session Management Implementation](./SESSION_MANAGEMENT_IMPLEMENTATION.md)

---

## 🤝 Need Help?

Contact the team or check the documentation in the `/docs` folder.

**Happy Coding! 🚀**
