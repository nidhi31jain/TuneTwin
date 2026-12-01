# Publishing TuneTwin to the App Store (iPhone, iPad, Mac)

One build covers iPhone, every iPad, and (optionally) Apple-silicon Macs.

## 0. One-time setup on this Mac

1. Finish Xcode's install: `sudo xcodebuild -runFirstLaunch` (needed once after installing or updating Xcode).
2. Open **Xcode › Settings › Platforms** and install an **iOS** simulator runtime.
3. Join the [Apple Developer Program](https://developer.apple.com/programs/) (US$99/year). Use an **Organization** account if you want a company name on the store listing (needs a D-U-N-S number).
4. In **Xcode › Settings › Accounts**, sign in with that Apple ID.

## 1. Choose the bundle ID

The project uses `com.tunetwin.app`. Bundle IDs are unique across the whole App Store, so if that one is taken pick your own (for example `com.yourname.tunetwin`) and change it in **both** places:

- `capacitor.config.json` → `appId`
- Xcode › App target › **Signing & Capabilities** › Bundle Identifier

## 2. Signing

`npm run ios`, then in Xcode: **App** target › **Signing & Capabilities** › tick **Automatically manage signing** › choose your **Team**.

## 3. Test on real devices

Plug in an iPhone and an iPad (or use simulators) and check:

- [ ] Timer start / pause / stop, credits update
- [ ] **● Record** asks for microphone permission and records
- [ ] **Upload** opens Files and imports a Voice Memo (.m4a)
- [ ] **Compare & save** gives a score; tapping the strip plays both versions (also with the silent switch on)
- [ ] **Open in my email app** opens Mail; **Share…** opens the share sheet
- [ ] **Download backup** shares a .json file; **Restore backup** reads it back
- [ ] Rotate the iPad; try Split View
- [ ] Dark mode
- [ ] Quit and reopen the app: data is still there

Oldest device to test if you can: an iPhone 6s/SE (1st gen) or iPad Air 2 on iOS 15.

## 4. Create the app in App Store Connect

[appstoreconnect.apple.com](https://appstoreconnect.apple.com) › **Apps** › **+** › New App:

- Platforms: **iOS**
- Name: **TuneTwin** (must be unique on the store; have a backup like "TuneTwin: Practice Tracker")
- Primary language, bundle ID (from step 1), SKU (e.g. `tunetwin-ios`)

## 5. Store listing

- **Category:** Music (secondary: Education)
- **Age rating:** 4+
- **Privacy (App Privacy):** Data Collected → **Contact Info: Name, Email Address** (optional sign-up) and **User Content: Customer Support** (messages sent with Feedback & questions). Linked to the user: yes. Used for tracking: no. Purpose: **Developer's Communications** and **App Functionality** (support). Nothing else is collected: practice data, coach analysis and audio stay on the device. See [SIGNUPS.md](SIGNUPS.md).
- **Content model ("bring your own music"):** TuneTwin ships no copyrighted music (the sample, Twinkle Twinkle, is public domain). Users add their own recordings, files and video links; these stay on the device and in the user's own iCloud Drive / Google Drive backups. No server copies, no sharing between users, no catalogue. Video links play in the official YouTube/Vimeo player and TuneTwin records the sound through the microphone; it never downloads from those services (App Store guideline 5.2.3). Keep it this way for MusicXML import too. Put this line in the description and the privacy policy: *"You're responsible for having the right to use the music you import. TuneTwin doesn't upload, store or share it."*
- **Privacy policy URL:** required. `www/privacy.html` is ready (support contact: vjain143@gmail.com). Also enter that address as the **Support URL** contact in App Store Connect. Host it with GitHub Pages: repo Settings › Pages › deploy from `main`, folder `/www` isn't allowed, so either copy it to `/docs` or use the URL of any page you control.
- **Screenshots:** required for 6.9" iPhone and 13" iPad (others are scaled from these). Take them in the simulator with ⌘S.
- Description, keywords (e.g. `practice,piano,music,timer,lesson,ukulele,guitar,violin,teacher`), support URL.

## 6. Upload a build

1. Bump the version: Xcode › App target › **General** › Version (e.g. 1.0.0) and Build (1, 2, 3… must increase every upload).
2. Select **Any iOS Device (arm64)** as the destination.
3. **Product › Archive**, then **Distribute App › App Store Connect › Upload**.
4. The build appears in App Store Connect after processing (10–30 min). Test it first with **TestFlight**.

## 7. Mac (optional, free)

In App Store Connect › your app › **Pricing and Availability**, keep **"Make this app available on Mac computers with Apple silicon"** ticked. The iPad version then runs on M-series Macs with no extra work.

## 8. Submit for review

Pick the build, answer the export-compliance question (the app already declares it uses no non-exempt encryption), and **Submit for Review**.

### Review tips

Apple's guideline 4.2 rejects apps that are "just a website". TuneTwin works fully offline, uses the microphone, the Files picker and the share sheet, and stores data on the device, which is what reviewers look for. In the review notes, say: *"Tap Load demo take on the sample piece, then Compare, to see the audio comparison without playing an instrument."*
