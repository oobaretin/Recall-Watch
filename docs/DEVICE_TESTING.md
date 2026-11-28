# Device testing (Personal Team / free Apple ID)

Recall Watch is set up so a **Personal Team** can sign and run on your iPhone without paid-only capabilities.

## Target settings

- **Bundle ID:** `com.recallwatch.app`
- **Signing:** Automatic, team **Osagie Obaretin** (`CUQHSM7ZW4` in the project)
- **Entitlements:** empty (no Push) until you join the Apple Developer Program

## If Xcode says “No profiles for com.recallwatch.app were found”

1. Open `ios/RecallWatch.xcodeproj` → **RecallWatch** target → **Signing & Capabilities**.
2. Check **Automatically manage signing** and select your **Personal Team**.
3. Remove any paid-only capabilities with the **−** button:
   - **Push Notifications**
   - **In-App Purchase** (optional for device runs; keep **StoreKit Configuration** in the scheme for local subscription testing)
4. **Product → Clean Build Folder**, then build again. Xcode should create a new **iOS Team Provisioning Profile** for this App ID.

If it still fails:

- **Xcode → Settings → Accounts** → your Apple ID → **Manage Certificates** → ensure an **Apple Development** certificate exists (Xcode can create one).
- Connect the iPhone, unlock it, trust the Mac, and pick the device as the run destination.
- If the bundle ID is registered on another Apple account, change **Bundle Identifier** to something you own (e.g. `com.osagieobaretin.recallwatch`) on the **Signing & Capabilities** tab only for local testing.

Personal-team builds on device expire after about **7 days**; rebuild from Xcode to re-sign.

## When you join the $99 program

Re-add **Push Notifications** and **In-App Purchase**, restore `aps-environment` in `RecallWatch/entitlements`, and follow `docs/CLOUD_SETUP.md`.