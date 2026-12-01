# TuneTwin to-do list

Decisions on the "TuneTwin Update" page (29 Nov 2026) and what's still open.

## Done

- [x] **Gems on/off flag.** Users switch it in **Settings › Practice › 💎 Gems** (stored as `settings.gemsOn`); `GEMS_DEFAULT` in `www/index.html` sets the starting value. Previously only `FEATURES.gems` in code. Turning it off hides the gem count, the Gems panel and gem tiles, and stops new gems being awarded. Gems already earned are kept and come back when it's turned on again.
- [x] **Update popup.** On start, if `version.json` lists a newer build, a popup asks the user to update. See `docs/RELEASING.md`.
- [x] **Keep user data across updates.** Already the case: data is stored on the device, and updates don't touch it.

## Not doing (for now)

- **Trading gems for achievement points.** Dropped. Achievement points come from practice only and gems from the tools only.
- **Gems to unlock AI.** Dropped. No gem "payments" for any feature.
- **Verification-code login.** Not needed while TuneTwin has no accounts or server. Revisit only if accounts are added (e.g. for teachers).

## On hold

- [ ] **Customisation store** (profile picture, wallpaper, theme, unlocked with achievement points). On hold because of GDPR: a profile photo, especially of a child, is personal data.
  - Lower-risk option if wanted later: a set of built-in avatars, wallpapers and themes to choose from or unlock with achievement points. No photo upload, nothing leaves the device.

## Practice coach roadmap (from 1 Dec 2026)

The app stays named **TuneTwin**; "Practice coach" is a feature inside it. Design rule: an **analysis engine** turns each take into numbers on the device; the **coaching engine** only reads those numbers (rules now, maybe a language model later), so audio never leaves the device.

### Phase 1: on the device (started 1 Dec 2026)

- [x] Analysis engine (`perfMetrics` in `www/index.html`): note accuracy, rhythm, tempo consistency, dynamics (loudness shape and range against the original), articulation (how long notes are held; exact with MIDI, estimated from audio), hand balance (digital piano via MIDI velocity), hardest passages with estimated bar numbers (assumes 4/4, needs a known tempo).
- [x] Metrics saved on each take (`take.metrics`).
- [x] Coach rules (`coachIssues`): weak area → why → recommended exercise for that passage (the Technique Lab table), with Loop-this-spot and metronome buttons.
- [x] "Performance analysis" and "Practice coach" on the Learn results; coach tip under the Learn bar.
- [x] Today's plan on Home (`planToday`): warm-up from the top weak area, focus piece (target, exam date, score gap, days since played), run-through, Note Quest or ear training; tick off items.
- [x] Trends over several takes (e.g. "your tempo consistency improved from 55% to 78% this week").
- [x] Speed trainer: the loop gets faster after each repeat (start %, step, every N repeats, up to %); "Not clean" holds the speed; the reached speed becomes the piece's tempo. Not yet automatic "clean" detection.
- [x] Coach summary in the progress report (metrics, focus, exercise, trend per piece).

### Phase 2: real scores

- [ ] MusicXML import, score with real bar numbers (replaces estimated bars), wait mode and hands separately with MIDI, loop by bars.

### Phase 3: needs a server or accounts

- [ ] Chat coach with a language model (reads only the numbers), Teacher Connect. Decide hosting, cost per user and parental consent (GDPR) first.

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

## Ideas from leading music-learning apps (gap list, 29 Nov 2026)

Features that well-known apps offer and TuneTwin doesn't yet. Grouped by effort. Tick or delete as decisions are made.

### Quick wins (on the device, days not weeks)

- [ ] **Speed trainer** (pro metronome and slow-down apps): when looping a section, raise the tempo a little after each clean repeat, e.g. 70% → 75% → … → 100%.
- [ ] **Metronome upgrades** (pro metronome apps): subdivisions (eighths, triplets, sixteenths), accent patterns, a count-in before recording, and a visual flash mode.
- [ ] **Tuner extras** (dedicated tuner apps): alternate tunings (Drop D, DADGAD, open G, baritone ukulele, 5-string bass), a strobe-style display, and per-string auto-advance.
- [ ] **Keep the audio of every take** (practice-journal apps): hear how a piece sounded a month ago against today.
- [ ] **Practice journal**: a short note per session ("bars 5–8 still rushed") shown in the log and the report.
- [ ] **Daily practice reminders** (Duolingo-style apps): local notifications at a chosen time, streak reminders, and a "streak freeze". Needs the Capacitor Local Notifications plugin.
- [ ] **More ear training** (dedicated ear-training apps): chord quality (major, minor, diminished, augmented), scales, and simple rhythm and melody dictation.
- [ ] **Rhythm trainer**: tap along to a pattern on screen; score how steady and accurate the taps are.

### Big wins (more work, still on the device)

- [ ] **Wait mode with the digital piano** (piano course apps): the score stops at each note until the right key is pressed. Great with USB MIDI, which TuneTwin already reads.
- [ ] **Hands separately** (piano course apps): practise the left or right hand alone; TuneTwin plays or ignores the other hand.
- [ ] **Import real sheet music**: MusicXML from notation apps or a teacher; show it as the reference score and follow along with the moving bar line. PDF viewing and annotation (sheet-music reader apps) is a separate, larger step.
- [ ] **Sight-reading level test** (sight-reading apps): a short graded test that gives a level score and tracks it over time; it extends Note Quest.
- [ ] **Transpose the original** (slow-down apps): change the key without changing speed. Needs a pitch-shift step in the player.
- [ ] **Chord detection and a chord library** (guitar apps): show chord names over the score; fingering charts for guitar and ukulele.
- [ ] **Structured lessons**: short guided exercises by level (scales, technique, theory). TuneTwin's own content, so no licensing needed.
- [ ] **Bluetooth MIDI** pairing screen, and Bluetooth page-turner pedals for the score view.

### Needs a server, accounts or licences (decide later)

- [ ] **Song library with graded arrangements** (piano and guitar course apps): needs music publishing licences.
- [ ] **Leaderboards and weekly challenges** (gamified apps): needs accounts and a server; consider child safety (GDPR).
- [ ] **Teacher studio**: assignments, students' practice and scores, messages (practice-tracking apps for teachers). This is the planned "professional" app; see the login roles section above.
- [ ] **Automatic iCloud Drive sync** (opt-in): needs the paid Apple Developer account (iCloud capability). Today: manual backups to iCloud Drive / Google Drive via Files, plus the iPad's own iCloud Backup.
- [ ] **Google Drive sign-in backup** (opt-in, Android especially): needs a Google Cloud project and OAuth; data would leave the device only when the user turns it on.
- [ ] **AI stem separation** (stem-separation apps): remove the piano or voice from a recording to play along. Heavy models; probably server-side.

### Suggested order

1. Speed trainer, metronome upgrades, count-in, tuner alternate tunings (small, high value every day).
2. Keep take audio, practice journal, reminders (motivation and progress you can hear).
3. Wait mode and hands separately with MIDI (the biggest leap for piano learners).
4. MusicXML import, sight-reading level test, more ear training.
