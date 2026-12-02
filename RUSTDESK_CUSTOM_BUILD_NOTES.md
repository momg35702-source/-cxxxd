# Custom Android RustDesk build notes

## Changes
- Android Flutter connection entry points reject file-transfer sessions; Android peer menus no longer show transfer actions.
- Rust Android client rejects file-transfer sessions even if a caller bypasses Flutter.
- Rust Android host-side session permissions never grant file-transfer capability. Desktop builds retain their existing file-transfer permission behavior.
- The scam warning remains visible, but the 12-second countdown is removed. The user can immediately choose **I Agree** or **Decline**. The warning cannot be permanently dismissed from this dialog.
- Removed the Android overlay permission requirement and stopped the floating overlay service from being launched.
- Android MediaProjection consent and the foreground screen-sharing notification are retained.

## Validation status
- Source edits and ZIP integrity were checked.
- No Flutter, Gradle, Rust/Cargo build, emulator test, or physical-device test was run. Do not treat this source archive as a verified APK.
- Desktop-only file-transfer UI and behavior remain in the repository; the Android client and host paths are blocked.
