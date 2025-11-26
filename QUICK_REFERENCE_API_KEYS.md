# 🔑 API Keys - Quick Reference Card

## 🚀 Quick Setup (New Developers)

```bash
# 1. Copy example config
cd ListSmartAI/Config
cp Config-Dev-Example.plist Config-Dev.plist

# 2. Edit Config-Dev.plist and add your keys

# 3. Verify it's gitignored
git status  # Should NOT show Config-Dev.plist

# 4. Build and run!
```

---

## 📁 File Locations

```
Config-Dev-Example.plist  → Template (safe to commit)
Config-Dev.plist          → Your keys (NEVER commit)
Environment.swift         → Environment detection
ConfigManager.swift       → Key access logic
```

---

## 🔍 How to Get API Keys

### Spoonacular:
1. Go to: https://spoonacular.com/food-api
2. Sign up (free)
3. Get key from dashboard
4. Free: 150 requests/day

### Firebase:
- Already configured
- Use existing GoogleService-Info.plist
- Contact team for access

---

## ✅ Verify Setup

### Check Console Logs:
```
✅ Development:
🔑 Using Spoonacular API key from Environment Config (Development)

✅ Production:
🔑 Using Spoonacular API key from Remote Config

❌ Problem:
⚠️ WARNING: Using hardcoded API key
```

### Check Gitignore:
```bash
git status
# Config-Dev.plist should NOT appear
```

---

## 🔄 Key Rotation (Every 90 Days)

### Development:
1. Generate new key
2. Update Config-Dev.plist
3. Share with team
4. Revoke old key

### Production:
1. Firebase Console → Remote Config
2. Update `spoonacular_api_key`
3. Publish changes
4. Revoke old key after 48h

---

## 🚨 Emergency: Key Exposed

```bash
# 1. Revoke key immediately (provider dashboard)

# 2. Generate new key

# 3. Remove from git (if committed)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch Config-Dev.plist" \
  --prune-empty --tag-name-filter cat -- --all

# 4. Update configs

# 5. Notify team
```

---

## 📚 Full Documentation

- **API_KEY_MANAGEMENT.md** - Complete guide
- **DEVELOPER_SETUP.md** - Setup instructions
- **API_KEYS_IMPLEMENTATION_SUMMARY.md** - Overview

---

## 🆘 Common Issues

### "API key is missing"
→ Check Config-Dev.plist exists and has real keys

### "Config file not found"
→ Add Config-Dev.plist to Xcode project

### Keys not working
→ Verify keys are not placeholder values

### Git shows Config-Dev.plist
→ Check .gitignore, run: `git rm --cached Config-Dev.plist`

---

## 🎯 Remember

- ❌ **NEVER** commit API keys
- ✅ **ALWAYS** use Config-Dev.plist for development
- ✅ **ALWAYS** use Remote Config for production
- 🔄 **ROTATE** keys every 90 days
- 🔒 **SHARE** keys securely (1Password)

---

**Need Help?** Check the full documentation or contact the team!
