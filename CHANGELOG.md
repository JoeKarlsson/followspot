# Changelog

## 0.3.0 (2026-12-11)

### Added

- Each release's disk image carries a signed build provenance attestation, so you can check a download came from this repo's CI: `gh attestation verify Followspot-<version>.dmg -R JoeKarlsson/followspot`. Releases are immutable, so a published DMG can't be swapped out later.
- macOS app: launching with `-openScript <path>` opens that script.
- The README links the new website, sums up the features, and shows a current recording.

### Fixed

- Keyboard and VoiceOver users can reach every prompter control. Focus rings are visible, key hints meet 4.5:1 contrast, and the toolbar stays up while one of its controls has focus. With Reduce Motion on, the script jumps to the reading line instead of scrolling, and the Mac app follows the standard menu layout.
- macOS app: opening a script whose file is gone shows an alert naming the missing file, instead of leaving the previous script on screen.
- macOS app: a scripts folder or settings file that can't be written now shows an error instead of failing quietly, and the open script stays saveable when the scripts folder can't be read (on an unplugged drive, say).
- Failed script saves, opens and list refreshes report their error, and settings or reading positions that can't be stored say so.
- The control window's microphone and camera pickers list the prompter's devices.

### Security

- CI jobs on Linux, including the release job, can only reach the hosts they need, so a compromised dependency can't send anything elsewhere.

## 0.2.0 (2026-09-29)

### Added

- A native macOS app (`macos/`). The prompter page runs in its own window, with a bundled static whisper-server (Metal) and an app icon. CI builds a DMG for every push, and attaches it to the GitHub Release for each `v*` tag.
  - A scripts folder (`~/Documents/Followspot` by default). The control window can switch, create, and edit scripts.
  - Settings (⌘,): microphone and camera, model, VAD, fast mode, keep the display awake while listening, hide from screen recordings, float on top, port, and extra whisper-server flags.
  - Global ⌃⌥ shortcuts that work while another app is in front.
  - Model downloads are verified against Hugging Face's SHA-256 and resume after a dropped connection.
  - Fast mode (`-ac 512`) is on by default for medium and large models. It measured about 3x faster on large-v3-turbo, but slower in the worst case on base.en, so small models run without it.
  - CI checks that the app passes whisper-server the same flags as `./followspot`.
- The prompter remembers your place in each script (the 50 most recent), recognizing a script by its opening words and finding your spot again after edits. R starts over.
- The first-run script is now a short spoken guide: how following works, how to format scripts (hidden notes, stage directions, the ignored header and footer), the main keys, and a practice script at the end. The README GIF records from `public/recipe.md` instead.
- macOS app: the control window's editor asks before closing, quitting, or switching scripts with unsaved edits, and won't overwrite a file that changed in another editor without asking. `macos/make-signing-identity.sh` gives local builds a fixed signature, so macOS stops asking for camera, microphone, and Documents access after every rebuild. The app also checks GitHub for new versions once a day.
- Presentation clickers and foot pedals: Page Up / Page Down move by paragraph, and B or `.` (a clicker's "blank screen" button) toggles listening.
- The settings dialog lists microphones and cameras as soon as the page can see their names, instead of only after the next start.

### Fixed

- The control window no longer flickers to "Not connected" every couple of seconds while the prompter is idle. The prompter now sends its state at least once a second.

- A short final phrase after a pause (e.g. "the script.") now finishes the script instead of leaving the highlight two words short.

### Changed

- Linux is now tested: CI builds whisper-server from source and runs the end-to-end check on Ubuntu for every pull request. The README has the build steps.
- The end-to-end check replays recorded speech fixtures (`npm run e2e`, any OS) instead of needing macOS `say`; `npm run fixtures` re-records them.
- `FOLLOWSPOT_THREADS` overrides the launcher's thread count, and it prints the value at startup.

## 0.1.0 (2026-09-24)

### Added

- Voice-following browser teleprompter backed by a local whisper.cpp server.
- Fuzzy speech-to-script alignment that tolerates misheard, skipped, and ad-libbed words.
- Whisper prompt built from the words just read, for better spelling of names.
- Coast mode that keeps the script moving when you're talking but nothing has matched yet.
- Hover control bar: text size, column width, top and bottom margins, reading line, mirror, and fullscreen.
- Click any word to jump there.
- Markdown scripts with ignored header and footer sections and dimmed stage directions; live reload on save; drag and drop.
- `./followspot` launcher with model discovery, `download` subcommand, and passthrough flags for whisper-server. Works on macOS and Linux.
- Voice activity detection: `./followspot download vad` fetches the Silero VAD model, and the launcher enables it automatically when present (`--no-vad` to opt out). Silence and room noise no longer produce phantom words.
- Unit tests, a `say`-based end-to-end simulator, and GitHub Actions CI.
- README demo GIF, recorded through the real pipeline by `tools/record-demo.mjs`.
