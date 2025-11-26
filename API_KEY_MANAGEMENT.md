# 🔐 API Key Management Guide

## Overview
This guide explains how to securely manage API keys and secrets in ListSmartAI across different environments.

---

## 🏗️ Architecture

### Three-Tier Configuration System:

1. **Firebase Remote Config** (Production)
   - Primary source for production API keys
   - Allows key rotation without app updates
   - Secure, server-side management

2. **Environment Config Files** (Development/Staging)
   - Local `.plist` files for development
   - Not committed to version control
   - Easy local testing

3. **Fallback Defaults** (Emergency Only)
   - Empty by default
   - Should never contain real keys in production

---

## 📁 File Structure

```
ListSmartAI/
├── Config/
│   ├── Environment.swift              # Environment detection & config
│   ├── Config-Dev-Example.plist       # Template (committed to git)
│   ├── Config-Dev.plist               # Your actual keys (gitignored)
│   └── Config-Staging.plist           # Staging keys (gitignored)
├── Services/
│   └── ConfigManager.swift            # Unified config access
└── .gitignore                         # Excludes sensitive files
```

---

## 🚀 Setup Instructions

### For New Developers:

#### 1. Copy the Example Config
```bash
cd ListSmartAI/Config
cp Config-Dev-Example.plist Config-Dev.plist
```

#### 2. Add Your API Keys
Edit `Config-Dev.plist`:
```xml
<dict>
    <key>SPOONACULAR_API_KEY</key>
    <string>YOUR_ACTUAL_API_KEY_HERE</string>
    
    <key>FIREBASE_API_KEY</key>
    <string>YOUR_ACTUAL_FIREBASE_KEY_HERE</string>
</dict>
```

#### 3. Verify .gitignore
Ensure `Config-Dev.plist` is listed in `.gitignore`:
```
# API Keys and Secrets - NEVER COMMIT THESE
**/Config-Dev.plist
**/Config-Staging.plist
```

#### 4. Test Configuration
Run the app in DEBUG mode. Check console for:
```
🔑 Using Spoonacular API key from Environment Config (Development)
```

---

## 🔄 API Key Rotation

### When to Rotate Keys:
- ✅ Accidentally committed to version control
- ✅ Suspected unauthorized access
- ✅ Regular security maintenance (every 90 days)
- ✅ Team member departure
- ✅ Moving to production

### How to Rotate Keys:

#### Development Keys:
1. Generate new API key from provider (Spoonacular, etc.)
2. Update `Config-Dev.plist` locally
3. Share new key securely with team (1Password, etc.)
4. Revoke old key after 24 hours

#### Production Keys (Firebase Remote Config):
1. Log into [Firebase Console](https://console.firebase.google.com/)
2. Navigate to: **Remote Config**
3. Update `spoonacular_api_key` parameter
4. Click **Publish changes**
5. Keys update across all app instances within 1 hour
6. Revoke old key after 48 hours

---

## 🌍 Environment-Specific Configuration

### Development
- **Source:** `Config-Dev.plist`
- **Fetch Interval:** Immediate (0 seconds)
- **Logging:** Enabled
- **Session Timeout:** 30 minutes

### Staging
- **Source:** `Config-Staging.plist` + Remote Config
- **Fetch Interval:** 10 minutes
- **Logging:** Enabled
- **Session Timeout:** 20 minutes

### Production
- **Source:** Firebase Remote Config ONLY
- **Fetch Interval:** 1 hour
- **Logging:** Disabled
- **Session Timeout:** 15 minutes

---

## 🔒 Security Best Practices

### ✅ DO:
- Use Firebase Remote Config for production
- Keep `Config-Dev.plist` in `.gitignore`
- Use different API keys for each environment
- Rotate keys regularly (every 90 days)
- Share keys securely (1Password, LastPass)
- Monitor API usage for anomalies
- Revoke keys immediately if compromised

### ❌ DON'T:
- Commit API keys to version control
- Hardcode keys in source code
- Share keys via email or Slack
- Use production keys in development
- Reuse keys across projects
- Store keys in plain text files
- Leave default/example keys in production

---

## 🚨 Emergency: Key Exposed

If an API key is accidentally committed or exposed:

### Immediate Actions (Within 1 Hour):

1. **Revoke the Exposed Key**
   - Go to API provider dashboard
   - Immediately revoke/delete the key

2. **Generate New Key**
   - Create replacement key
   - Update Firebase Remote Config (production)
   - Update local config files (development)

3. **Remove from Git History**
   ```bash
   # If just committed (not pushed)
   git reset --soft HEAD~1
   git reset HEAD Config-Dev.plist
   
   # If already pushed (requires force push)
   git filter-branch --force --index-filter \
     "git rm --cached --ignore-unmatch Config-Dev.plist" \
     --prune-empty --tag-name-filter cat -- --all
   
   git push origin --force --all
   ```

4. **Notify Team**
   - Alert all developers
   - Provide new keys securely
   - Update documentation

5. **Monitor Usage**
   - Check API logs for unauthorized usage
   - Monitor costs/quotas
   - Set up alerts

---

## 📊 Monitoring & Alerts

### Set Up Monitoring:

#### Firebase Remote Config:
- Monitor fetch success rate
- Track parameter changes
- Set up change notifications

#### API Usage:
- Monitor Spoonacular API quota
- Set up usage alerts (80%, 90%, 100%)
- Track error rates

#### Security:
- Enable Firebase App Check
- Monitor authentication failures
- Track unusual access patterns

---

## 🧪 Testing Configuration

### Test Script:
```swift
// Add to your test suite
func testAPIKeyConfiguration() {
    let configManager = ConfigManager.shared
    let apiKey = configManager.spoonacularAPIKey
    
    // Verify key is not empty
    XCTAssertFalse(apiKey.isEmpty, "API key should not be empty")
    
    // Verify key is not placeholder
    XCTAssertNotEqual(apiKey, "YOUR_API_KEY_HERE")
    
    // Verify key format (if applicable)
    XCTAssertTrue(apiKey.count > 20, "API key should be valid length")
}
```

### Manual Testing:
1. **Development:**
   ```
   Check console: "Using API key from Environment Config (Development)"
   ```

2. **Production:**
   ```
   Check console: "Using API key from Remote Config"
   ```

3. **Fallback:**
   ```
   Remove all configs → Should show error or use empty key
   ```

---

## 📝 Configuration Checklist

### Before Committing Code:
- [ ] No API keys in source code
- [ ] `Config-Dev.plist` in `.gitignore`
- [ ] No hardcoded secrets in `ConfigManager.swift`
- [ ] Example files have placeholders only
- [ ] README updated with setup instructions

### Before Production Deploy:
- [ ] All keys in Firebase Remote Config
- [ ] Production keys different from dev/staging
- [ ] Old keys revoked
- [ ] Monitoring and alerts configured
- [ ] Team trained on key rotation process

### Regular Maintenance (Every 90 Days):
- [ ] Rotate all API keys
- [ ] Review access logs
- [ ] Update documentation
- [ ] Verify .gitignore still working
- [ ] Test key rotation process

---

## 🔗 Useful Links

- [Firebase Remote Config Documentation](https://firebase.google.com/docs/remote-config)
- [Spoonacular API Dashboard](https://spoonacular.com/food-api/console)
- [Apple Security Best Practices](https://developer.apple.com/security/)
- [OWASP API Security](https://owasp.org/www-project-api-security/)

---

## 📞 Support

### Questions?
- Check `Environment.swift` for environment detection
- Check `ConfigManager.swift` for key access logic
- Review console logs for configuration source

### Issues?
- Verify `.gitignore` is working: `git status`
- Check file exists: `ls -la ListSmartAI/Config/`
- Verify Remote Config in Firebase Console

---

## ✅ Summary

**Current Status:**
- ✅ Environment-based configuration implemented
- ✅ `.gitignore` configured to exclude sensitive files
- ✅ Three-tier configuration system (Remote Config → Environment → Fallback)
- ✅ Example files provided for developers
- ✅ Security best practices documented

**Next Steps:**
1. Copy `Config-Dev-Example.plist` to `Config-Dev.plist`
2. Add your actual API keys
3. Test in development mode
4. Configure Firebase Remote Config for production
5. Set up monitoring and alerts

---

**Last Updated:** October 17, 2025  
**Version:** 1.0  
**Status:** Complete ✅
