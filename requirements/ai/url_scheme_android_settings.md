# Android URL Scheme Implementation - Settings Host

## Issue
The Android app was not opening when URL schemes with "settings" host were provided. The URL structure was:
`mytaptrack://settings?http=...&key=...&graphql=...`

## Root Cause
1. AndroidManifest.xml only had intent filters for "config" and "student" hosts, not "settings"
2. MainActivity's handleIntent method only handled "config" and "student" hosts
3. SystemConfig.setConfig method didn't handle the "graphql" parameter
4. QRCodeEndpointsConfig class didn't support the graphql field

## Solution
1. **AndroidManifest.xml**: Added intent filter for "settings" host:
   ```xml
   <intent-filter>
       <action android:name="android.intent.action.VIEW" />
       <category android:name="android.intent.category.DEFAULT" />
       <category android:name="android.intent.category.BROWSABLE" />
       <data android:scheme="mytaptrack" android:host="settings" />
   </intent-filter>
   ```

2. **MainActivity.kt**: Added handleSettingsUrl method that works like handleConfigUrl but navigates to settings

3. **QRCodeEndpointsConfig.kt**: Added graphql field and constructor support

4. **SystemConfig.kt**: Added graphqlEndpoint field and updated setConfig to handle graphql parameter

## URL Scheme Patterns
- `mytaptrack://config?http=...&key=...` - Configuration, navigates to home
- `mytaptrack://settings?http=...&key=...&graphql=...` - Settings configuration, navigates to settings
- `mytaptrack://student?token=...` - Student token handling

## Learning
When adding new URL scheme hosts, always ensure:
1. Intent filter is added in AndroidManifest.xml
2. Handler method is added in MainActivity
3. All required parameters are supported in the configuration classes
4. Navigation destination is appropriate for the use case