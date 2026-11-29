# TuneTwin

A practice companion for music students, starting with piano. **Time your practice, earn credits, record yourself against a reference track, and see how close your playing is to it.**

TuneTwin is a web app (`www/`) packaged as a native app with [Capacitor](https://capacitorjs.com). The same code runs as:

| Platform | Status | Minimum version |
|---|---|---|
| iPhone | ✅ Xcode project in `ios/` | iOS 15.0 |
| iPad (all models that run iPadOS 15) | ✅ same app, universal | iPadOS 15.0 |
| Mac with Apple silicon | ✅ via "Designed for iPad" (opt in on App Store Connect) | macOS 11 |
| Android phones & tablets | 🔜 one command away, see [docs/ANDROID.md](docs/ANDROID.md) | Android 6.0 (API 23) |
| Web browser | ✅ open `www/index.html` or host `www/` anywhere | Safari 15 / Chrome 80 |

iOS 15 runs on every iPhone from the iPhone 6s (2015) onwards and every iPad from the iPad Air 2 / iPad mini 4 / iPad 5th gen onwards, so TuneTwin reaches the same devices as an iOS 13 or 14 build would (Xcode 27 cannot target anything older than iOS 15).

## What it does

- **Practice timer and achievement points.** Assigned pieces earn 1 credit per 10 minutes. Anything else earns 1 credit per 60 minutes. Leftover minutes carry over. Daily goal, streak, and charts of time per day and per piece.
- **Record and compare.** Record (or import) a reference track and your own take. TuneTwin lines them up and scores notes/chords, timing, speed and (for single-note instruments) tuning, and marks the spots to practise.
- **Targets and sections.** Each piece has a target score, a target date and named sections. The progress report shows whether you're on track.
- **Progress report.** Opens Mail with the report filled in, or shares it to Messages, WhatsApp and other apps.
- **Multiple instruments.** Piano, ukulele, guitar, violin, voice, each with separate achievement points and hours.
- **Private by design.** Audio is analysed on the device (FFT chroma/pitch features + dynamic time warping). Nothing is uploaded; there is no server and no account.

## Project layout

| Path | What it is |
|---|---|
| `www/index.html` | The whole app (HTML, CSS, JS, no build step) |
| `www/guide.html` | In-app user guide |
| `www/capacitor.js` | Capacitor runtime, copied from `node_modules` by `npm run sync` |
| `www/icon-*.png` | Web / home-screen icons |
| `ios/` | Native Xcode project (Swift Package Manager, no CocoaPods needed) |
| `capacitor.config.json` | App id (`com.tunetwin.app`), name, platform settings |
| `resources/icon-1024.png` | Master app icon; regenerate with `npm run icon` (`scripts/make-icon.swift`) |
| `docs/APP_STORE.md` | Step-by-step App Store release checklist |
| `docs/ANDROID.md` | How to add and publish the Android app |

## Develop

Requirements: macOS, Xcode 15 or later, Node.js 20+.

```bash
npm install
npm run serve          # try the web version at http://localhost:8080
npm run ios            # copy www/ into the iOS project and open Xcode
```

In Xcode choose an iPhone or iPad simulator (or your own device) and press ▶ Run.

After editing anything in `www/`, run `npm run sync` (or `npm run ios`) so the native project picks up the change.

Command-line build check: `npm run build:ios:sim`.

## On-device AI

Full recordings are written out as notes by Spotify's open-source **Basic Pitch** model (Apache-2.0), bundled in `www/vendor/basic-pitch.js` and `www/models/basic-pitch/`. It runs offline with TensorFlow.js (WebGL, CPU fallback). Rebuild the bundle with `npm run vendor`. See `www/vendor/NOTICE.txt`.

## How data is stored

- **App:** a JSON file in the app's private `Library` folder (included in iCloud/computer backups), plus reference tracks in IndexedDB. Backups export through the Share sheet; restore from Files.
- **Web:** `localStorage` + IndexedDB in the browser, with download/restore backup buttons.

## Publishing

- iPhone / iPad / Mac: see [docs/APP_STORE.md](docs/APP_STORE.md)
- Android: see [docs/ANDROID.md](docs/ANDROID.md)
