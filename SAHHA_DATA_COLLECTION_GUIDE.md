# Sahha Health Data Collection Setup Guide

Complete guide to fix the sleep worker, enable background data collection, and generate real health data.

---

## 🔧 Step 1: Rebuild the App (CRITICAL!)

### Fixed Issues:
✅ **Sleep Worker Error** - Added Health Connect dependency  
✅ **Background Collection** - Added necessary Android permissions

### Rebuild Command:

```powershell
# Clean build (recommended)
flutter clean
flutter pub get
flutter run --release
```

**OR for faster rebuild:**
```powershell
flutter run --release
```

**Why rebuild is necessary:**
- Android dependencies were updated (Health Connect)
- New permissions were added to AndroidManifest
- These changes require a fresh build to take effect

---

## 📱 Step 2: Grant All Permissions

### A. Health Connect Permissions (CRITICAL for data collection)

**How to Grant:**

1. **Open Health Connect app** on your Android device
2. **Tap "App permissions"**
3. **Find "Afia Wellness"**
4. **Enable ALL permissions:**
   - ✅ Activity
   - ✅ Active calories burned
   - ✅ Basal body temperature
   - ✅ Basal metabolic rate
   - ✅ Blood glucose
   - ✅ Blood pressure
   - ✅ Body fat
   - ✅ Body temperature
   - ✅ Body water mass
   - ✅ Bone mass
   - ✅ Distance
   - ✅ Exercise
   - ✅ Floors climbed
   - ✅ Heart rate
   - ✅ Heart rate variability
   - ✅ Height
   - ✅ Lean body mass
   - ✅ Oxygen saturation
   - ✅ Respiratory rate
   - ✅ Resting heart rate
   - ✅ Sleep
   - ✅ Steps
   - ✅ Total calories burned
   - ✅ VO2 max
   - ✅ Weight

**Alternative Method (from app):**
1. Open Afia Wellness app
2. Go to Sensors/Settings screen
3. Tap "Enable Sensors" button
4. Grant permissions when prompted

---

### B. Android System Permissions

**How to Grant:**

1. **Go to:** Settings → Apps → Afia Wellness → Permissions
2. **Enable:**
   - ✅ **Physical activity** (for step counting)
   - ✅ **Notifications** (for data sync alerts)
   - ✅ **Camera** (if using profile features)

---

### C. Battery Optimization (CRITICAL for background collection)

**Disable battery optimization to keep app running:**

**Method 1: Settings**
1. Go to: Settings → Apps → Afia Wellness
2. Tap "Battery"
3. Select "Unrestricted" or "Allow background activity"
4. **Also check:** "Remove restrictions" if shown

**Method 2: Developer Options (Recommended)**
1. Go to: Settings → System → Developer options
2. Find "Don't keep activities"
3. Make sure it's **OFF**
4. Find "Background check"
5. Make sure Afia Wellness is **NOT** restricted

---

### D. Background Data (CRITICAL)

1. Go to: Settings → Apps → Afia Wellness → Mobile data & Wi-Fi
2. Enable:
   - ✅ Background data
   - ✅ Unrestricted data usage

---

## 🏃 Step 3: Keep App Running in Background

### A. Enable Foreground Service

The app uses foreground services to keep running. You'll see a persistent notification saying:

```
📊 Sahha: Syncing health data
```

**This is NORMAL and REQUIRED!** Do not dismiss or disable this notification.

---

### B. Prevent App from Being Killed

**On Xiaomi/MIUI:**
1. Settings → Apps → Manage apps → Afia Wellness
2. Enable "Autostart"
3. Battery saver → No restrictions
4. Lock app in recent apps (tap 🔒 icon)

**On Samsung/OneUI:**
1. Settings → Apps → Afia Wellness
2. Battery → Optimize battery usage → All apps
3. Turn OFF for Afia Wellness
4. Lock app in recent apps

**On Huawei/EMUI:**
1. Settings → Apps → Afia Wellness
2. Battery → App launch
3. Manage manually
4. Enable all options

**On stock Android:**
1. Lock app in recent apps (swipe up, tap 🔒 icon on Afia Wellness)
2. Settings → Battery → Battery optimization
3. Select "All apps"
4. Find Afia Wellness → Don't optimize

---

### C. Keep Screen On (Optional - for testing)

**For active testing only:**
1. Settings → Display → Screen timeout
2. Set to 30 minutes
3. Keep phone plugged in
4. Open Afia Wellness and let it run

**⚠️ Note:** This drains battery! Only use for initial setup/testing.

---

## 🚶 Step 4: Generate Real Health Data

### A. Daily Activities (REQUIRED!)

**For Sahha to collect meaningful data, you MUST do these activities:**

#### 🏃 **Activity & Steps** (CRITICAL)
- ✅ Walk at least **3,000-10,000 steps per day**
- ✅ Take stairs (floors climbed)
- ✅ Go for a run or brisk walk
- ✅ Do some exercises (jumping jacks, push-ups)
- ✅ Carry your phone while walking!

**Tip:** Use Health Connect app to verify steps are being counted.

#### 😴 **Sleep** (CRITICAL)
- ✅ Sleep with phone on bedside table
- ✅ Keep phone charged during sleep
- ✅ Sleep at least **6-8 hours**
- ✅ Maintain regular sleep schedule
- ✅ Phone should detect when you're in bed

#### 💓 **Heart Rate** (if device supports)
- ✅ If you have a smartwatch, sync it
- ✅ Use fitness apps that record heart rate
- ✅ Some phones can measure HR with camera

#### 🏋️ **Exercise Sessions**
- ✅ Record workouts in Health Connect
- ✅ Use fitness apps (Google Fit, Samsung Health)
- ✅ Minimum 15-30 minutes per session
- ✅ Types: walking, running, cycling, strength training

---

### B. Sync Third-Party Apps (Recommended)

**Connect these apps to Health Connect:**

1. **Google Fit** - Auto-tracks steps, activity
2. **Samsung Health** - Tracks everything on Samsung devices  
3. **Fitbit** - Syncs wearable data
4. **Strava** - For running/cycling
5. **Sleep as Android** - Advanced sleep tracking
6. **Mi Fit** - For Xiaomi wearables

**How to connect:**
1. Open Health Connect app
2. Tap "App permissions"
3. Find the app (e.g., Google Fit)
4. Grant write permissions
5. Open that app and enable Health Connect sync

---

### C. Manual Data Entry (for testing)

**You can manually add data in Health Connect:**

1. Open **Health Connect** app
2. Tap **"Browse data"**
3. Select data type (e.g., Steps, Sleep)
4. Tap **"+ Add data"**
5. Enter values and save

**Example entries:**
- **Steps:** 5,000 steps for today
- **Sleep:** 8 hours, 11 PM - 7 AM
- **Weight:** Your current weight
- **Heart rate:** 70 bpm

---

## 📊 Step 5: Verify Data Collection

### A. Check Health Connect

1. Open **Health Connect** app
2. Tap **"Browse data"**
3. Check if data is appearing:
   - Steps for today
   - Sleep sessions
   - Exercise sessions
   - Heart rate readings

### B. Check Afia Wellness App

After 24 hours of data collection:
1. Open Afia Wellness
2. Go to **Home** screen
3. Pull down to refresh
4. Check if health metrics are showing

### C. Check Sahha Dashboard

1. Go to [Sahha Dashboard](https://dashboard.sahha.ai)
2. Login with your Sahha account
3. Find your profile by External ID: `794aecf5-b5e4-4547-979a-03d733a7e19a`
4. Check if data is appearing (may take 24-48 hours)

---

## ⏰ Timeline for Data Availability

| Time | What to Expect |
|------|----------------|
| **0-4 hours** | Sensors collecting, no data in API yet |
| **4-12 hours** | Some raw data collected, still processing |
| **12-24 hours** | Initial analysis starting |
| **24-48 hours** | ✅ Full data available in API |
| **48+ hours** | ✅ Trends and insights available |

---

## 🔍 Troubleshooting

### Problem 1: Steps Not Counting

**Solutions:**
- Enable Physical Activity permission
- Carry phone while walking (in pocket or hand)
- Check if step sensor is working: Settings → About phone → Status
- Install Google Fit and enable Health Connect sync
- Some phones require Google Fit for step counting

---

### Problem 2: Sleep Not Recording

**Solutions:**
- Keep phone on bedside table (not under pillow!)
- Keep phone charged during sleep
- Sleep at least 6 hours
- Install "Sleep as Android" app and sync with Health Connect
- Manually add sleep data in Health Connect for testing

---

### Problem 3: App Killed in Background

**Solutions:**
- Lock app in recent apps
- Disable battery optimization
- Enable autostart (on MIUI/EMUI)
- Don't use task killer apps
- Don't use "Clear all" in recent apps
- Check notification: if you see "Syncing health data", it's working!

---

### Problem 4: No Data in Sahha API After 24 Hours

**Solutions:**
1. **Check if you actually generated data:**
   - Open Health Connect
   - Browse data
   - Verify steps/sleep exist

2. **Trigger manual sync:**
   - Open Afia Wellness
   - Go to Sensors screen
   - Tap "Sync Now" (if available)
   - OR pull down to refresh on Home screen

3. **Check authentication:**
   ```dart
   // In app, check logs:
   I/flutter: Sahha.isAuthenticated: true
   I/flutter: Sahha profile: 794aecf5-b5e4-4547-979a-03d733a7e19a
   ```

4. **Re-trigger analyze:**
   - Wait 24 hours
   - Open app
   - Go to Home screen
   - Pull down to refresh
   - This triggers analyze endpoint

---

### Problem 5: Sleep Worker Still Failing

**If after rebuild you still see the error:**

1. **Check Health Connect version:**
   - Open Play Store
   - Search "Health Connect"
   - Update to latest version

2. **Clear Health Connect cache:**
   - Settings → Apps → Health Connect
   - Storage → Clear cache
   - Relaunch app

3. **Reinstall app:**
   ```powershell
   flutter clean
   flutter run --release --uninstall-first
   ```

---

## 📋 Daily Checklist for Data Collection

**Do this EVERY DAY for best results:**

- [ ] Walk at least 5,000 steps (carry phone!)
- [ ] Sleep 6-8 hours with phone nearby
- [ ] Keep app running (check notification)
- [ ] Phone not in battery saver mode
- [ ] App not killed in recent apps
- [ ] Check Health Connect has data
- [ ] Internet connection available
- [ ] Phone charged to 20%+

---

## 🎯 Quick Commands Reference

### Rebuild App (After Dependencies Update)
```powershell
# Full clean rebuild
flutter clean
flutter pub get
flutter run --release

# Quick rebuild
flutter run --release
```

### Check App Logs
```powershell
# View real-time logs
flutter logs

# Filter Sahha logs only
flutter logs | Select-String "Sahha"

# Filter sleep worker logs
flutter logs | Select-String "Sleep"
```

### Useful ADB Commands
```powershell
# Grant all permissions at once
adb shell pm grant com.afiawellness.app android.permission.ACTIVITY_RECOGNITION
adb shell pm grant com.afiawellness.app android.permission.POST_NOTIFICATIONS

# Check battery optimization
adb shell dumpsys deviceidle whitelist

# Force sync (if app has sync button)
adb shell am broadcast -a android.intent.action.QUICKBOOT_POWERON
```

---

## ✅ Success Indicators

**You'll know it's working when you see:**

1. **Persistent notification:** "Sahha: Syncing health data"
2. **App logs showing:**
   ```
   I/flutter: ✅ Sahha SDK authenticated
   I/flutter: ✅ Sensors requested: SahhaSensorStatus.enabled
   D/Sahha: enableSensors result: error=null | sensor status=true
   ```
3. **Health Connect has data** (steps, sleep, etc.)
4. **After 24-48 hours:** Sahha API returns data (not empty arrays)
5. **No sleep worker errors** in logs

---

## 🚀 What to Do NOW

1. **Rebuild the app:**
   ```powershell
   flutter clean
   flutter run --release
   ```

2. **Grant all permissions** (Health Connect + System)

3. **Disable battery optimization**

4. **Start walking!** (3,000+ steps today)

5. **Sleep tonight** (6-8 hours, phone nearby)

6. **Keep app running** (don't kill it)

7. **Check tomorrow** (after 24 hours)

---

## 📞 Need Help?

**Check these resources:**

- **Sahha Dashboard:** https://dashboard.sahha.ai
- **Health Connect:** Settings → Apps → Health Connect
- **App Logs:** `flutter logs`
- **Profile ID:** `794aecf5-b5e4-4547-979a-03d733a7e19a`

---

## 🎉 Expected Results After 48 Hours

**You should see:**

✅ Steps data (daily totals)  
✅ Sleep sessions (duration, quality)  
✅ Activity scores  
✅ Heart rate readings (if available)  
✅ Exercise sessions  
✅ Health trends  
✅ Wellness scores  
✅ Biomarkers  

**Your Sahha profile will be fully activated and ready to provide health insights!** 🎊

---

**Last Updated:** March 5, 2026  
**Status:** ✅ Sleep Worker Fixed, Ready for Data Collection  
**Next Check:** March 7, 2026 (after 48 hours)
