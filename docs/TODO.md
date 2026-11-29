# TuneTwin to-do list

Decisions on the "TuneTwin Update" page (29 Nov 2026) and what's still open.

## Done

- [x] **Gems on/off flag.** `FEATURES.gems` in `www/index.html`. Turning it off hides the gem count, the Gems panel and gem tiles, and stops new gems being awarded. Gems already earned are kept and come back when it's turned on again.
- [x] **Update popup.** On start, if `version.json` lists a newer build, a popup asks the user to update. See `docs/RELEASING.md`.
- [x] **Keep user data across updates.** Already the case: data is stored on the device, and updates don't touch it.

## Not doing (for now)

- **Trading gems for credits.** Dropped. Credits come from practice only and gems from the tools only.
- **Gems to unlock AI.** Dropped. No gem "payments" for any feature.
- **Verification-code login.** Not needed while TuneTwin has no accounts or server. Revisit only if accounts are added (e.g. for teachers).

## On hold

- [ ] **Customisation store** (profile picture, wallpaper, theme, unlocked with credits). On hold because of GDPR: a profile photo, especially of a child, is personal data.
  - Lower-risk option if wanted later: a set of built-in avatars, wallpapers and themes to choose from or unlock with credits. No photo upload, nothing leaves the device.

## Later: "Tempo" AI practice coach

Not required for now. Rules from the design page, to keep for when it's built:

- [ ] Tempo must know the user's progress (practice time, scores, targets) to give suggestions.
- [ ] Tempo learns how the user learns (e.g. visually) and breaks each goal into small steps.
- [ ] Two pages:
  - **TempoAI:** a chat with the coach.
  - **Work:** content Tempo generated to help the user, and Tempo's suggestions on what to practise next.
- [ ] Before building: decide where the AI runs (on the device or a server), what data it can see, parental consent for children under 16 (GDPR), and the cost per user.

## To decide: login roles (Student, Teacher, Hobbyist)

The idea: choose a role when starting. **Student** is the current app. **Teacher** adds a **Students** page showing each student's progress. **Hobbyist** is the normal app without mock exams and similar features.

Recommendation:

1. **Now: add Student and Hobbyist as a choice on the welcome screen and in Settings.** Both work on the device with no accounts. Hobbyist hides the mock exam, the exam goal and target dates, and keeps the timer, record-and-compare, tools and credits.
2. **Teachers in the meantime:** students send the existing progress report (PDF or email) to their teacher. No accounts needed.
3. **Later: the Teacher role with a Students page.** This needs accounts, a server and parental consent, because a teacher would see children's data. Build it after the pilot with teachers and once the company is set up. This is also when a login (and possibly verification codes) would come back.

## Small follow-ups

- [ ] `www/guide.html` still describes gems. Hide that section when `FEATURES.gems` is off, or note that it may be switched off.
- [ ] Fill in `iosUrl` / `androidUrl` in `www/version.json` once TuneTwin is in the stores.
