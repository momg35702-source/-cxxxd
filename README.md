# Remote Two v4 — capture + Firebase session-control foundation

- Package: `com.remote.two`
- Minimum Android: API 26 (Android 8.0)
- Target SDK: 35

## Added in v4

- Firebase session request creation with a short pending-request expiry.
- Per-host inbox so a host reads only their own incoming requests.
- Explicit host approve/deny actions, participant checks, session expiry and close helpers.
- Firebase signaling storage helpers for SDP offer/answer and ICE candidates. These are control-plane helpers, not a WebRTC implementation.
- Home screen controls for registering the device, requesting a session by the host Firebase UID, and approving/denying incoming requests.
- Device presence registers its `onDisconnect` handler before setting the device online.
- Native input bridge now requires a session ID for every remote action.

## MediaProjection

`MainService.kt` obtains Android's MediaProjection token only after the Android system consent screen, starts a foreground service, creates a `VirtualDisplay` and `ImageReader`, converts captured frames to JPEG, and emits them to Flutter through `com.remote.two/frames`. The app has a local preview for checking capture. This is not remote streaming: the frames are not yet fed into a WebRTC video track.

## Remote input

`RemoteInputService.kt` supports accessibility gestures (tap, long press, swipe/drag, scroll), global navigation, and focused editable text operations. Every action requires the exact short-lived local session ID lease. The host approval UI issues that lease after Firebase approval. A remote WebRTC DataChannel is not yet connected to this input bridge, so remote devices cannot yet deliver input events through the network.

Android AccessibilityService does not provide a universal arbitrary hardware-key injection API. Text editing is limited to focused editable controls and app/platform behavior.

## Firebase setup

The existing `google-services.json` is retained. Review and publish `database.rules.json` in Firebase Realtime Database Rules before testing. Firebase anonymous authentication is still used by the device registry; production deployments should add a stronger account/device identity and recovery strategy. The inbox and session records are separate paths to keep host inbox reads scoped to the authenticated host.

The included signaling methods write/read SDP and ICE data only after approval checks in the client. Firebase Security Rules are the final authorization boundary and must be tested in the Firebase Rules Emulator before production. Do not treat client-side checks as a substitute for server-enforced authorization.

## Still not complete

- WebRTC `RTCPeerConnection` creation and offer/answer/ICE listener wiring.
- A WebRTC video source/track that carries the MediaProjection frames to a remote viewer.
- Remote viewer UI and remote input DataChannel integration.
- Two-way audio capture/playback and microphone foreground-service lifecycle.
- Clipboard synchronization protocol.
- TURN service deployment and credential rotation.
- End-to-end tests on Android 8–16 and real network conditions.

## Build

```bash
flutter pub get
flutter analyze
flutter build apk --debug
```

This archive was not compiled because Flutter/Android SDK tooling is not available in the current build environment. The GitHub Actions workflow is included, but a green workflow and physical-device test are still required before calling this build verified. No zero-crash guarantee is made.

## RustDesk reference

RustDesk Kotlin/Flutter Android sources were used as architectural references only. No GPL-3.0 source was copied into this project. Review upstream licensing before reusing any upstream implementation.

## MainService update (v5)

`android/app/src/main/kotlin/com/remote/two/MainService.kt` is Remote Two's native
screen-capture foreground service. It is intentionally named `MainService` (there is
no separate `ScreenCaptureService.kt` in this version). It uses the user's Android
MediaProjection consent, registers the MediaProjection stop callback before creating
a VirtualDisplay, captures RGBA frames through ImageReader, converts frames to JPEG,
and emits them on `com.remote.two/frames` for the local Flutter preview. It also
bounds capture dimensions, throttles local frame delivery, handles display-size changes
by resizing the existing VirtualDisplay, and releases capture resources on stop.

This is not yet a WebRTC sender: EventChannel frame delivery stays on the same device.
A WebRTC VideoCapturer/VideoTrack, peer negotiation, remote viewer, and TURN deployment
are still required before another device can receive the live screen. Firebase remains
the session/signaling control plane and does not carry the video frames.

The Android launcher activity is explicitly `.MainActivity` so the native consent
bridge is actually used instead of FlutterActivity being launched directly.

## Remote input service update (v6)

`RemoteInputService` now provides a Remote Two-native, expiring-session-gated action adapter for tap, long-press/right-click, swipe/drag, vertical scroll, Back/Home/Recents, focused text replacement/insertion, selection, Backspace/Delete and IME Enter where Android exposes it. It also accepts a normalized `mouseEvent` shape (`phase`: `click`, `rightClick`, `wheelUp`, `wheelDown`, or `drag`). Every call must include the exact approved `sessionId`.

This is not a drop-in RustDesk `InputService`: RustDesk protobuf messages, `KeyEventConverter`, `FFI`, `SCREEN_INFO`, and its native engine are intentionally not dependencies. Standard Android AccessibilityService does not provide unrestricted hardware-key injection, so full keyboard layout/key-down translation is not claimed. The service is an input execution layer; Remote Two still needs its authenticated WebRTC DataChannel to deliver remote actions to this native bridge.
