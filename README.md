# Remote Two — Kotlin integration prototype

Package: `com.remote.two` · Minimum Android: 8.0 (API 26)

This archive is an **implementation prototype**, not a completed production remote-desktop client. It contains native Android building blocks and a Flutter method-channel bridge. Do not advertise all remote-control features as operational yet.

## Included in this upgrade

- Firebase anonymous sign-in/device registration foundation (existing starter).
- `MainActivity.kt` method channel for screen-capture consent, accessibility actions and clipboard operations.
- `ScreenCaptureService.kt`: MediaProjection consent result is handed to a foreground service with a persistent, visible notification.
- `RemoteInputService.kt`: user-enabled AccessibilityService with tap, long-press, swipe and Back/Home/Recents primitives.
- `ClipboardBridge.kt`: explicit clipboard read/write bridge (Android background clipboard restrictions apply).
- `SessionApproval.kt`: incoming-request notification helper; **not a complete server-verified approval protocol**.
- Flutter `NativeBridge` wrapper.
- Flutter WebRTC dependency already declared in `pubspec.yaml`.

## Still required before the eight features are complete

1. **Live screen streaming:** connect MediaProjection frames to an encoder/WebRTC video track; implement rotation, resize, frame pacing and lifecycle recovery. The service currently establishes the consented projection and notification but does not publish video.
2. **Remote input:** add authenticated session command transport, coordinate normalization against the displayed frame, swipe endpoints, text/key event policy and command throttling. Accessibility must be enabled manually by the device owner.
3. **Keyboard:** implement a tested key-code/text protocol. Android does not allow arbitrary injection into every secure/system surface; this prototype does not bypass those restrictions.
4. **Back/Home/Recents:** route actions only after session approval and verify AccessibilityService availability.
5. **Audio:** request RECORD_AUDIO at runtime, implement AudioRecord/AudioTrack or WebRTC audio tracks, echo cancellation and microphone foreground-service handling on Android 14+.
6. **Clipboard sync:** add change detection, session authorization, user controls and conflict handling; Android restricts background clipboard reads.
7. **Remote connection:** implement device discovery, online presence, expiring one-time session tokens and WebRTC offer/answer/ICE signaling in Realtime Database. Firebase is signaling only; media travels over WebRTC.
8. **Session approval:** implement a visible in-app accept/reject screen, backend authorization checks, expiry, revocation, session teardown and audit events. Never accept a request solely because a notification was received.

## Required setup

- Replace `android/app/google-services.json` with the Firebase client config for package `com.remote.two` (the supplied config is included as received; verify it belongs to the intended project).
- Configure Firebase Authentication (Anonymous or a stronger account method) and Realtime Database rules. Do not use public read/write rules.
- Configure STUN and a TURN service for reliable connections across NAT/mobile networks. Firebase Realtime Database is not a media relay.
- Install Flutter SDK and Android SDK; run `flutter pub get`, then `flutter analyze` and `flutter build apk --debug`.
- Test on real Android 8, 10, 13, 14, 15 and 16 devices. Android 14+ has stricter foreground-service and MediaProjection lifecycle requirements.

## Safety and consent

Screen capture begins only after Android's system consent dialog. The foreground notification remains visible while sharing. Accessibility must be explicitly enabled by the device owner. Remote input must be disabled until the host accepts the specific session and must stop immediately on rejection, revocation, disconnect or app exit.

## Build status

No APK build or device test is claimed for this archive. The current environment did not run Flutter/Gradle. Treat this as source code to continue integrating and validating, not as a release-ready app.
