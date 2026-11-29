# Collecting sign-ups in a Google Sheet

On first launch TuneTwin shows a welcome screen asking for **name**, **email** and an opt-in tick-box *"It's OK to email me in a few months to ask for feedback"*, with a **Skip for now** link (App Store guideline 5.1.1 doesn't allow forcing sign-up in an app that works without an account).

Each sign-up becomes a row in your Google Sheet:

| id | name | email | feedback_ok | platform | app_version | signed_up | updated | feedback_due |
|---|---|---|---|---|---|---|---|---|

`feedback_due` is 3 months after sign-up. Filter on `feedback_ok = yes` and `feedback_due` ≤ today to see who to email.

## Set it up (10 minutes)

1. Create a Google Sheet (e.g. **TuneTwin sign-ups**) in the Google account that should own the data.
2. **Extensions › Apps Script**. Delete the sample code and paste all of [`scripts/signups-apps-script.gs`](../scripts/signups-apps-script.gs). Save.
3. **Deploy › New deployment** › type **Web app**:
   - Execute as: **Me**
   - Who has access: **Anyone**
   - Press **Deploy**, approve the permissions, and copy the **Web app URL** (`https://script.google.com/macros/s/…/exec`).
4. In `www/index.html` set:
   ```js
   const SIGNUP_URL = 'https://script.google.com/macros/s/…/exec';
   ```
5. `npm run sync`, run the app, sign up with a test email, and check that a row appears in the **Signups** tab.
6. Optional: in Apps Script › **Triggers** › **Add trigger**, run `weeklyFeedbackDigest` weekly (time-driven). It emails you the people who became due for feedback that week.

If you change the script later, use **Deploy › Manage deployments › Edit › New version** so the URL stays the same.

## Feedback

Messages from **Settings › Feedback & questions** (feature ideas, questions, problems) are added to a **Feedback** tab in the same sheet: when received, type, message, name and email (only if the user allows replies), platform, app version and device. Without the sheet URL, Send opens the email app addressed to `SUPPORT_EMAIL` (set it with `npm run set-support -- you@example.com`), or the share sheet if that's empty too.

## How it behaves

- Sign-ups made offline are sent the next time the app is online.
- Editing details in **Profile** updates the same row (matched by a random id).
- **Profile › Remove my details** deletes the row and the local copy.
- Practice data and recordings are never sent anywhere.

## Things to know

- The web-app URL is inside the app, so anyone determined could post junk rows. The script validates and length-limits input and blocks spreadsheet formula injection. If spam ever appears, redeploy to get a new URL.
- **App Store privacy label:** declare **Contact Info › Name** and **Email Address**, *Linked to the user*, *Not used for tracking*, purpose **Developer's Communications**. See [APP_STORE.md](APP_STORE.md).
- If you have users in the EU/UK, the tick-box is unticked by default on purpose: consent must be opt-in.
