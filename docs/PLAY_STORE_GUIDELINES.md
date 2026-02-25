# Google Play Store — Health / Health Connect Guidelines

This document collects steps and suggested artifacts to help you submit an app that uses the Sahha SDK and Android Health Connect to the Google Play Store.

Important items
- Foreground service (health) permission and a short demo video are commonly required by Google.
- Health Connect permissions and declared data types must be reviewed in the Play Console.
- Provide a clear privacy policy and in-app explanations for sensitive health data.

Contents
- Overview
- Foreground service (video + manifest snippet)
- Health Connect: manifest guidance and review checklist
- Privacy policy & research use
- Play Console checklist

---

## Overview

Apps that access health data must follow strict privacy and security requirements. Health data is sensitive; only request what you need and explain to users why you need it.

Read the official Health Connect and Google Play policies before submission:
- Health Connect docs: https://developer.android.com/guide/health-and-fitness/health-connect
- Google Play policies (personal and sensitive data): https://support.google.com/googleplay/android-developer/answer/9888076

---

## 1) Foreground Service (Health)

The Sahha SDK may use a persistent foreground notification to collect health data. Google will often request a short video showing this behavior.

What to record:
- Open the app and navigate to the screen that starts the Sahha data collection (or the screen that triggers sensor enabling).
- Show the persistent notification appearing ("Gathering health insights" or your customized text).
- Show that the notification remains while the app is in background and that the service stops when expected.

Suggested manifest snippet (example only — adapt to your app):

```xml
<!-- Foreground service health permission (example) -->
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_HEALTH" />

<!-- Common runtime permission for foreground services (Android 9+): -->
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />

<!-- Sahha / Health Connect related permissions (illustrative) -->
<!-- Add only the data types you actually request in your app. -->
<!-- For example: steps, sleep, heart rate, blood_glucose, etc. -->
<!-- These are placeholders — consult Sahha + Health Connect docs for exact requirements. -->
<!-- <uses-permission android:name="android.permission.ACTIVITY_RECOGNITION"/> -->
```

Notes:
- The exact permission names you declare will depend on the sensors you enable. Declare only the sensors you actually use.
- Google Play may display all declared permissions in the submission review UI.

---

## 2) Health Connect integration & Play Console review

When you upload a release that declares Health Connect data types, Google Play may show an action in the Play Console under:

`Policy and programs → App content → Needs attention` → `Health apps` (or similar).

Google will ask you to:
- Confirm the Health Connect data types your app will access.
- Provide justifications for each READ data type. Use the justifications that closely match your app's use case (e.g., "Provide step count for activity tracking and goals").
- Provide a short explanation of how each data type is used in the app and link to your privacy policy.
- Provide a short demo video showing how the app uses Health Connect and the foreground service where applicable.

Health Connect & data types
- Only request READ access to the Health Connect records you actually need.
- The Health Connect review expects you to explain user benefits and to provide appropriate UI for requesting permissions.
- If your app uses Health Connect for research, complete the Fit & Health Research form (links available in the Play Console UI) and provide IRB/EC approvals as requested.

---

## 3) Privacy policy and data handling

- Link to your app's privacy policy in the Play Console and in-app where relevant.
- Sahha provides an End User Privacy policy you can reference; adapt it to your app as necessary.
- Make clear what data you collect, how long you keep it, where it is stored, and how users can delete their data.

---

## 4) Play Console submission checklist (recommended)

1. Record a short video that shows the foreground notification and the permission flows.
2. In your app, keep UI text that explains why you request Health data (permissions screen, onboarding, or a dedicated Health Permissions screen).
3. Declare only the necessary `uses-permission` entries in `AndroidManifest.xml`.
4. Fill out the Health Connect / Health Apps section under App content with accurate data types and justifications.
5. Provide a link to your privacy policy.
6. If applicable, complete the Fit & Health Research form and attach IRB documentation.
7. Include contact information for reviewers if they need to follow up.

---

## 5) Example wording you can reuse in the Play Console

- "This app uses Health Connect to read a user's step count, sleep and heart rate data to calculate personalized health scores and insights. Data is used solely to provide the user with health analytics and is not sold to third parties. Users can control which data is shared via the Health Connect permission screen or our in-app settings."

---

## 6) Developer notes
- Do not declare permissions you will not actually use — this may trigger additional review and increase rejection risk.
- Keep screenshots and video short and to the point. The video should clearly demonstrate the permission prompts and foreground notification.
- If you customize the foreground notification text, show that text in the video and provide the string value in your Play Console submission materials.

---

If you want, I can:
- Insert a sample `uses-permission` block into `android/app/src/main/AndroidManifest.xml` (I will create a copy/backup first),
- Or add an in-app 'Submission Help' screen that surfaces this doc and the video guidance.
