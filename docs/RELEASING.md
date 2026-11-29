# Releasing a new version (and the update popup)

When TuneTwin starts, it reads `version.json` and, if that file lists a newer **build** than the app itself, shows a popup asking the user to update. Updating never touches the user's data. On iPhone and iPad the first launch of a new build also saves a copy of the data file first (`Library/tunetwin-data-backup-build-N.json`, last three kept), as a safety net: pieces, practice history, credits, gems and recordings live on the device (the app's private Library folder, or the browser's storage on the web).

- **Web:** "Update now" reloads the page to get the new files.
- **iPhone, iPad, Android:** "Update now" opens the App Store or Google Play page. The popup only appears once the store link is filled in.

The app reads `version.json` from GitHub Pages: `https://nidhi31jain.github.io/TuneTwin/version.json` (the `UPDATE_URL` constant in `www/index.html`).

## version.json

```json
{
  "version": "1.1.0",
  "build": "2",
  "minBuild": "1",
  "notes": ["What's new, one short line each"],
  "iosUrl": "https://apps.apple.com/app/idXXXXXXXXXX",
  "androidUrl": "https://play.google.com/store/apps/details?id=com.tunetwin.app"
}
```

| Field | Meaning |
|---|---|
| `version` | The version name users see |
| `build` | A whole number. The popup appears when this is higher than the app's own `APP_BUILD` |
| `minBuild` | Builds lower than this get a popup **without** the "Later" button (use only for serious bugs) |
| `notes` | Shown in the popup as a short "what's new" list |
| `iosUrl`, `androidUrl` | Store pages. Leave empty until the app is published |

## Steps for each release

1. In `www/index.html`, raise `APP_VERSION` and `APP_BUILD`, and update the `WHATS_NEW` list.
2. Build and submit the app to the App Store / Google Play as usual (`docs/APP_STORE.md`, `docs/ANDROID.md`).
3. **Only after the new build is live in the stores**, update `www/version.json` with the same `version` and `build`, plus the store links and notes, and push. Otherwise app users see a popup for an update they can't download yet.

Pushing `www/` to `main` also publishes the web version, so web users get the new files and the popup at the same time.
