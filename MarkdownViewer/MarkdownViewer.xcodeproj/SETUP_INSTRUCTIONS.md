# How to Fix WebKit Crash - Setup Instructions

## What I Fixed:

1. ✅ **Updated WebView.swift** - Added better error handling and sandbox compatibility
2. ✅ **Updated HTMLTemplate.swift** - Removed base URL that was causing file access issues
3. ✅ **Created App.entitlements** - Added required permissions for WebKit

## What You Need to Do in Xcode:

### Step 1: Add the Entitlements File to Your Target

1. Open your project in Xcode
2. Find `App.entitlements` in the file navigator (left sidebar)
3. Click on your project name at the top of the file navigator
4. Select your app target
5. Go to the **"Signing & Capabilities"** tab
6. Look for **"Code Signing Entitlements"** field
7. If it's empty, click the folder icon and select `App.entitlements`
   - Or just type: `App.entitlements`

### Step 2: Clean and Rebuild

1. Press **Cmd + Shift + K** (Product → Clean Build Folder)
2. Press **Cmd + B** (Product → Build)
3. Press **Cmd + R** (Product → Run)

## What the Entitlements Do:

- **com.apple.security.app-sandbox** - Enables App Sandbox (required for Mac apps)
- **com.apple.security.network.client** - Allows network connections (needed by WebKit)
- **com.apple.security.files.user-selected.read-only** - Allows reading files you open
- **com.apple.security.cs.allow-jit** - Allows JavaScript to run (required for WebKit)
- **com.apple.security.cs.allow-unsigned-executable-memory** - Allows WebKit processes to run

## If It Still Crashes:

Check the Xcode console and look for error messages. The app should now print helpful debugging info like:
- "WebView navigation failed: ..."
- "WebView process terminated - reloading"

These will help us diagnose any remaining issues!

## Testing:

1. Run the app
2. Click "Open File..." or press Cmd+O
3. Select a markdown file (.md)
4. It should display without crashing!
