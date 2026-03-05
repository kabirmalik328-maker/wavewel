# 🚀 SAHHA DATA COLLECTION - QUICK SETUP CHECKLIST

**Print this and check off as you complete each step!**

---

## ⚡ STEP 1: REBUILD APP (CRITICAL - DO THIS FIRST!)

```powershell
flutter clean
flutter pub get
flutter run --release
```

- [ ] App rebuilt successfully
- [ ] App installed on phone
- [ ] No build errors

**Why?** We fixed the sleep worker and added permissions.

---

## 📱 STEP 2: GRANT PERMISSIONS (5 minutes)

### A. Health Connect Permissions

1. Open **Health Connect** app
2. Tap "App permissions"
3. Find "Afia Wellness"
4. Enable **ALL** permissions:
   - [ ] Activity
   - [ ] Sleep
   - [ ] Steps
   - [ ] Heart rate
   - [ ] Exercise
   - [ ] (Enable ALL others too!)

### B. System Permissions

Settings → Apps → Afia Wellness → Permissions:
- [ ] Physical activity - **ALLOW**
- [ ] Notifications - **ALLOW**

---

## 🔋 STEP 3: BATTERY SETTINGS (CRITICAL!)

### Disable Battery Optimization

Settings → Apps → Afia Wellness → Battery:
- [ ] Select **"Unrestricted"**
- [ ] OR **"Allow background activity"**
- [ ] Remove any restrictions

### Background Data

Settings → Apps → Afia Wellness → Mobile data:
- [ ] **Enable** Background data
- [ ] **Enable** Unrestricted data usage

---

## 🔒 STEP 4: KEEP APP RUNNING

### Lock App in Recent Apps
- [ ] Swipe up (show recent apps)
- [ ] Find Afia Wellness
- [ ] Tap 🔒 lock icon
- [ ] **DON'T** swipe it away!

### Check Notification
- [ ] You should see: "Sahha: Syncing health data"
- [ ] **DON'T** dismiss this notification!
- [ ] This means app is running ✅

---

## 🏃 STEP 5: GENERATE DATA (TODAY!)

### Must Do Today:
- [ ] Walk **3,000+ steps** (carry phone!)
- [ ] Do some **exercise** (15+ min)
- [ ] Sleep **6-8 hours** tonight (phone on bedside)
- [ ] Keep phone **charged**

### Optional (Helps):
- [ ] Install **Google Fit**
- [ ] Sync Google Fit with Health Connect
- [ ] Record workout in Health Connect

---

## ✅ STEP 6: VERIFY IT'S WORKING

### Check Right Now:
- [ ] Open Afia Wellness app
- [ ] No crash/errors
- [ ] See "Syncing health data" notification
- [ ] App not killed in background

### After Walking 1000 Steps:
- [ ] Open **Health Connect**
- [ ] Browse data → Steps
- [ ] See today's steps counted

### After 24 Hours:
- [ ] Open Afia Wellness
- [ ] Pull down to refresh (Home screen)
- [ ] Check if data appears

### After 48 Hours:
- [ ] Should see scores/metrics
- [ ] Health data in API
- [ ] Profile activated on Sahha dashboard

---

## 🛑 COMMON MISTAKES - AVOID THESE!

❌ **DON'T:**
- Kill app in recent apps
- Clear all apps
- Enable battery saver
- Turn off background data
- Dismiss "Syncing" notification
- Forget to carry phone while walking
- Sleep without phone nearby

✅ **DO:**
- Lock app in recent apps
- Keep notification visible
- Carry phone while walking
- Sleep with phone on bedside table
- Keep phone charged
- Walk 3,000+ steps daily
- Sleep 6-8 hours

---

## 🔍 TROUBLESHOOTING

### App keeps getting killed?
- [ ] Lock in recent apps
- [ ] Disable battery optimization
- [ ] Enable autostart (MIUI/EMUI)

### Steps not counting?
- [ ] Enable Physical Activity permission
- [ ] Install & sync Google Fit
- [ ] Carry phone while walking

### Sleep not recording?
- [ ] Phone on bedside table
- [ ] Sleep 6+ hours
- [ ] Install "Sleep as Android" + sync

### No data after 48 hours?
- [ ] Check Health Connect has data
- [ ] Pull down to refresh in app
- [ ] Check app logs: `flutter logs`
- [ ] Verify authenticated: should see "Sahha.isAuthenticated: true"

---

## 📊 SUCCESS INDICATORS

**You'll know it's working when:**

✅ Notification shows: "Sahha: Syncing health data"  
✅ Logs show: "✅ Sahha SDK authenticated"  
✅ Health Connect has data (steps, sleep)  
✅ After 48h: Sahha API returns data  
✅ No sleep worker errors in logs  

---

## 🎯 YOUR PROFILE INFO

**External ID:** `794aecf5-b5e4-4547-979a-03d733a7e19a`  
**Account:** Sahha Sandbox  
**Setup Date:** March 5, 2026  
**Expected Data:** March 7, 2026 (+ 48 hours)

---

## 📞 QUICK COMMANDS

### Rebuild App
```powershell
flutter clean && flutter pub get && flutter run --release
```

### Check Logs
```powershell
flutter logs | Select-String "Sahha"
```

### View App Details
```powershell
flutter devices
flutter --version
```

---

## ⏱️ TODAY'S TODO

**Before you sleep tonight:**

- [x] ✅ App rebuilt
- [x] ✅ Permissions granted
- [x] ✅ Battery optimization disabled
- [x] ✅ App locked in recent apps
- [ ] 🚶 Walk 3,000+ steps
- [ ] 💪 Do 15+ min exercise
- [ ] 😴 Sleep 6-8 hours (phone nearby)
- [ ] 🔌 Keep phone charged

---

## 📅 NEXT STEPS

| Date | Action |
|------|--------|
| **Today (Mar 5)** | Setup, walk, generate data |
| **Tonight** | Sleep 6-8 hours, phone nearby |
| **Tomorrow (Mar 6)** | Continue normal activities, check data |
| **Mar 7** | Check Sahha API for results |
| **Mar 8+** | Full data should be available |

---

## 🎉 DONE!

Once you complete this checklist:
- ✅ Sleep worker is fixed
- ✅ App runs in background
- ✅ Permissions granted
- ✅ Data collection started

**Just live your normal life and the app will collect data automatically!**

Check back in 48 hours to see your health insights! 🎊

---

**Questions?** Read: `SAHHA_DATA_COLLECTION_GUIDE.md`  
**Profile Guide?** Read: `SAHHA_USER_PROFILE_GUIDE.md`  
**Quick Reference?** Read: `SAHHA_PROFILE_QUICK_REFERENCE.md`
