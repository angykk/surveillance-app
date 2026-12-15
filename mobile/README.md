# mobile

The KeepWatch Flutter app. One app, two modes: **Camera Mode** (streams video, detects motion, records clips) and **Viewer Mode** (signs in, watches cameras live, browses motion history). See the [repo README](../README.md) for the full setup (Supabase project, LiveKit, server) and how the pieces fit together.

## Running it

```
cp .env.example .env   # fill in SERVER_IP, SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY
flutter pub get
flutter run
```

The phone must be able to reach `SERVER_IP` and the LiveKit server — same Wi-Fi as the computer running them, for local testing.

## Structure (`lib/`)

- `main.dart`, `config.dart` — app entry point and `.env`-backed config.
- `auth/` — Supabase sign-in (`sign_in_screen.dart`, `session.dart`) and the `viewer_gate.dart` that keeps Viewer Mode behind a signed-in session.
- `camera/` — Camera Mode: `camera_screen.dart` runs the live stream, `pair_camera_screen.dart` scans a viewer's pairing QR code, `clip_upload_queue.dart` queues finished clips (up to 500 MB) when offline and uploads them once reconnected, `device_credentials.dart` stores the paired device's identity, `thumbnail.dart` generates a clip's thumbnail, `serial_task.dart` is a small helper for running tasks one at a time.
- `motion/` — on-device motion detection: `motion_detector.dart` (OpenCV background subtraction), `person_detector.dart` (the bundled `yolox_nano.onnx` model, used to filter motion down to "a person was seen" by default), `motion_event_gate.dart` (start/end sequencing), `motion_label.dart`.
- `health/` — `camera_health.dart` and `health_monitor.dart` track and report a camera's battery and thermal state to the server.
- `signaling/` — `signaling_client.dart` wraps the Socket.IO connection to the server; `camera_controls.dart` handles mic, torch, and lens-flip commands from a viewer.
- `api/` — REST calls to the server: `api_client.dart` (shared HTTP client + auth), `households_api.dart` (households, device pairing, invites), `motion_api.dart` (motion events and clips).
- `ui/` — screens and widgets: mode selection (`mode_select_screen.dart`), camera list (`camera_list_screen.dart`), live viewing (`viewer_screen.dart`), motion history (`motion_timeline.dart`), pairing (`pairing_code_screen.dart`), household invites (`invite_screen.dart`, `accept_invite_screen.dart`), plus theming, clip actions, rename dialog, and shared widgets.

## Tests

```
flutter analyze
flutter test
```

`test/fixtures/` holds sample frames (`person.jpg`, `no_person.jpg`) used by the motion/person-detector tests.
