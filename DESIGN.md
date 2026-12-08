# DESIGN.md

How Followspot looks, as built. Every value below is read from the code and names its file. If this file and the code disagree, the code wins and this file gets fixed in the same commit. There is no DECISIONS.md yet; the rules in `CLAUDE.md` and `.claude/rules/` outrank this file.

## 1. Overview

Followspot has two layers. The **prompter and control window** are one web page (`public/`) shown in a WKWebView: big, bold, light-on-black text with a single warm yellow for "you are here", built to be read through a beam-splitter glass from a few feet away. The **native shell** (`macos/Sources/Followspot/`) is plain AppKit and SwiftUI: a standard menu bar, a Settings window with grouped Forms, a first-run model sheet and a status view while the server loads, all in system colors and SF text styles.

It is not a branded app. There are no gradients, glows, illustrations, icon tiles or custom window chrome. The page is always dark (the prompter must not light up the room or the glass); the native parts follow the system appearance, except the status view, which is forced dark to match the black prompter window.

## 2. Colors

### Page (prompter, `public/style.css` `:root`)

| Name | Hex | Role | Source |
| --- | --- | --- | --- |
| `--bg` | `#000` | Prompter background | `public/style.css` |
| `--fg` | `#f5f5f5` | Unread script words, dialog text | `public/style.css` |
| `--read` | `#6b6b6b` | Words already read | `public/style.css` |
| `--now` | `#ffd84d` | Current word, primary button fill, slider accent, active toggle border, drop-zone border while dragging | `public/style.css` |
| `--cue` | `#d9a441` | Stage directions and bracketed notes (italic, 0.4em) | `public/style.css` |
| reading line | `rgba(255, 216, 77, 0.25)` | 2px reading-line rule | `public/style.css` `#reading-line` |
| word hover | `rgba(255, 216, 77, 0.18)` | Background of a word under the pointer | `public/style.css` `.w:hover` |
| HUD | `rgba(20, 20, 20, 0.8)`, text `#aaa` | Status panel, top left | `public/style.css` `#hud` |
| Toolbar | `rgba(24, 24, 24, 0.94)`, border `#333`, text `#ddd`, labels `#999`, key hints `#8c8c8c` (4.5:1 even with a bright camera showing through) | Hover control bar | `public/style.css` `#toolbar` |
| Button | `#2a2a2a`, border `#3a3a3a`, text `#eee`; hover `#353535` | Toolbar buttons | `public/style.css` |
| Toggle on | `#4a3f12` fill, `--now` border and text | Camera / Mirror when on | `public/style.css` `button.toggle.on` |
| Dialog | `#161616`, border `#333`; fields `#222` with `#444` border | Settings dialog (S key) | `public/style.css` `dialog` |
| Backdrop | `rgba(0, 0, 0, 0.6)` | Behind the Settings dialog | `public/style.css` |
| Status dot | off `#555`, listening `#3ddc84`, busy `#ffd84d`, error `#ff5a5a` | HUD and control window | `public/style.css`, `public/control.css` |
| Level meter | track `#333`, fill `#3ddc84` | Mic level in the HUD | `public/style.css` |
| Heard text | `#777` italic | Last transcript | `public/style.css` |
| Drop zone | text `#888`, 3px dashed `#333` | "Drop a script" empty state | `public/style.css` `#drop` |

### Page (control window, `public/control.css` `:root`)

Same `--fg`, `--read`, `--cue`, `--now` as the prompter, plus:

| Name | Hex | Role | Source |
| --- | --- | --- | --- |
| `--bg` | `#111` | Window background | `public/control.css` |
| `--panel` | `#181818` | Header and settings side panel | `public/control.css` |
| `--line` | `#333` | Borders between header, script and panel | `public/control.css` |
| `--dim` | `#999` | Latency, section headings, slider values, save state | `public/control.css` |
| Editor | `#0b0b0b`, border `--line` | Script text editor | `public/control.css` `#editor` |
| Key hints | `#818181` (4.5:1 on `#181818`) | Shortcut line under the settings panel | `public/control.css` `.keys` |
| Focus ring | 2px solid `--now`, 2px offset (editor: -1px, on its border) | Keyboard focus on buttons, inputs, selects, the editor | both CSS files |
| Current word | `#000` on `--now` | Current word is a filled yellow chip here, not yellow text | `public/control.css` `.w.now` |
| Save state | dirty `--now`, error `#ff8a8a` | "Unsaved" / save error text | `public/control.css` |
| Offline banner | `#3a1a1a` fill, `#ffb3b3` text, link `--now` | "The prompter isn't open" | `public/control.css` `#offline` |

**Accent rationing:** yellow `#ffd84d` marks exactly one thing in the script (the current word) and the one primary action (Listen). Everything else is grey. The cue amber `#d9a441` is darker and italic so stage directions never read as "now".

### Native shell

Apple semantic colors only: `.secondary` for captions and hints (`SettingsView.swift`, `Views.swift`), `.red` for a download error (`Views.swift`), and the user's accent color through standard controls. Two hard-coded exceptions: `StatusView` paints `Color.black` and forces `.preferredColorScheme(.dark)` (`Views.swift`), and every prompter/control `NSWindow` has `backgroundColor = .black` (`PrompterWindow.swift` `makeWindow`) so no white flashes before the page paints. There is no asset catalog and no custom brand color in Swift.

## 3. Typography

| Role | Font | Size | Weight | Line height | Where |
| --- | --- | --- | --- | --- | --- |
| Prompter script | system stack: `-apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif` (SF Pro on a Mac) | `--font-size`, default 64px (`app.js` `DEFAULT_SETTINGS`), 20 to 160px in steps of 2 (Settings), ±4 from the toolbar | 600 | 1.35 | `public/style.css` `#script` |
| Paragraph gap | same | 0.9em bottom margin | | | `public/style.css` |
| Stage direction | same, italic | 0.4em of the script size | 400 | | `public/style.css` `.cue` |
| HUD / toolbar | same | 13px | 400; primary button 600 | | `public/style.css` |
| Toolbar key hints | same | 11px | 400 | | `public/style.css` `#toolbar .keys` |
| Settings dialog heading | same | 18px | bold (h2 default) | | `public/style.css` |
| Settings dialog labels | same | 14px | 400 | | `public/style.css` |
| Drop zone | same | 28px, sub-line 16px | 400 | | `public/style.css` `#drop` |
| Control window base | same | 14px | 400 | | `public/control.css` |
| Control window script | same | 22px | 400 | 1.5 | `public/control.css` `#script` |
| Control panel headings | same, uppercase, 0.06em tracking | 12px | bold | | `public/control.css` `#panel h2` |
| Script editor | `ui-monospace, "SF Mono", Menlo, monospace` | 16px | 400 | 1.6 | `public/control.css` `#editor` |
| Numbers (latency, slider values) | `font-variant-numeric: tabular-nums` | | | | both CSS files |
| Native titles | SF Pro, `.title2` | text style | | | `Views.swift` |
| Native hints | SF Pro, `.caption`, `.secondary` | text style | | | `SettingsView.swift`, `Views.swift` |
| Server log / error detail | SF Mono, `.system(.caption, design: .monospaced)` | text style | | | `Views.swift` `StatusView` |

No web fonts are loaded; the page uses whatever system font the browser or WKWebView has.

## 4. Layout

**Prompter (`public/style.css`, `public/index.html`):**
- One centered text column, `--column-width` default 56vw (`app.js`), 20 to 100% of the window. It is centered horizontally so the text sits on the camera lens behind the glass.
- `#stage` is clipped by `--margin-top` and `--margin-bottom` (0 to 45% of the screen) so text only shows in the band of glass in front of the lens.
- The current line is kept on the **reading line** at `--reading-line`, default 45% of the text area, 10 to 90%.
- `#script` has `padding-bottom: 100vh` so the last line can still reach the reading line.
- HUD: fixed top left at 12px, `max-width: 28vw`. Toolbar: fixed, centered, 16px from the bottom, `max-width: calc(100vw - 32px)`, controls wrap (`flex-wrap`, gap 8px x 14px).
- Settings dialog: `width: min(460px, 92vw)`.
- Camera self-view fills the whole window (`object-fit: cover`) behind the text at `--camera-opacity`, default 25%.

**Control window (`public/control.css`):**
- Header (status row, heard line, nav buttons, script bar) over a two-pane `main`: script pane (flex 1, padding 24px 28px, `max-width: 44em` text) and a 300px settings panel on the right.

**Native windows:** sizes are under Responsive behavior.
- Model sheet: 480pt wide, 24pt padding, 14pt spacing (`Views.swift` `DownloadView`).
- Status view: 40pt padding, 16pt spacing, detail box up to 640x240 (`Views.swift` `StatusView`).

## 5. Responsive behavior

Followspot is a Mac app: the page only ever runs in its two resizable windows (or a desktop browser with `npm start`). Phones and touch are not a target.

- **Breakpoints:** the prompter has none; it scales from viewport units, which is what a prompter display needs: column `--column-width` in vw (`public/app.js:52`), HUD `max-width: 28vw` (`public/style.css:147`), toolbar `max-width: calc(100vw - 32px)` with wrapping controls (`public/style.css:178`), Settings dialog `min(460px, 92vw)` (`public/style.css:337`). The control window has one, `max-width: 720px` (`public/control.css:291`): the 300px settings panel moves under the script, full width, `max-height: 45vh`.
- **Narrow windows (390 and 320 px):** measured headless in WebKit (2026-12-08), neither page scrolls sideways at 320, 390, 1440 or 2560 px. The prompter `body` and `#stage` are `overflow: hidden` (`public/style.css:25`, `:37`), so at 64px text a 56vw column holds about one word per line and a word wider than the column runs past it: in the demo script "Authorization" ends at 455px in a 320px window (cut off by the window edge, no scroll) and at 526px in a 640px window (past the column, still on screen). Words never break mid-word. The toolbar wraps to six rows and stays on screen. The control window stacks header, script and settings in one column. The app never gets this narrow: see the native minimums below.
- **Wide (2560 px):** no max width; the prompter column stays 56vw (about 1430px) of 64px text centered on the lens, black on both sides. The control window's script text stops at `max-width: 44em` and the panel stays 300px; the rest is `#111` background.
- **Touch:** none. The page is driven by mouse, keyboard, presentation clickers and foot pedals (PageUp/PageDown, b, `.` in `public/remote.js`) and the global hotkeys. Buttons are 26px tall in the prompter toolbar and 31px in the control window (measured), checkboxes 12px: fine for a pointer, under 44px for a finger. No `(hover: hover)` or `(pointer: coarse)` rules.
- **Native windows** (`macos/Sources/Followspot/PrompterWindow.swift`): the prompter opens at 1200x800 with a minimum content size of 640x400 (`:30`, `contentMinSize` at `:250`), the smallest where the wrapped toolbar stays on screen and below the status panel (measured in WebKit). The control window opens at 1000x800 with a minimum of 640x480 (`:162`): header in two rows, room for the script above the stacked panel. Both are resizable, reflow through the CSS above, are full-screen primary (`:253`) and autosave their frames ("Prompter", "Controls") so the prompter reopens on the prompter display. Settings is a fixed 560x500, titled and closable only, not resizable (`SettingsView.swift:89`, `AppDelegate.swift:163`). No split-view handling beyond what full-screen primary gives.

## 6. Shapes and depth

| Element | Radius | Border | Shadow | Source |
| --- | --- | --- | --- | --- |
| Word highlight (hover) | 0.1em (prompter), 0.15em (control) | none | none | both CSS files |
| HUD | 8px | none | none | `public/style.css` |
| Toolbar | 12px | 1px `#333` | none | `public/style.css` |
| Buttons | 7px | 1px `#3a3a3a` | none | both CSS files |
| Fields and selects | 6px | 1px `#444` | none | both CSS files |
| Settings dialog | 12px | 1px `#333` | none (backdrop dims instead) | `public/style.css` |
| Dialog Done button | 8px | none | none | `public/style.css` |
| Drop zone | 16px | 3px dashed `#333` | none | `public/style.css` |
| Editor | 8px | 1px `--line` | none | `public/control.css` |
| Status dot | 50% | none | none | both CSS files |
| Level meter | 3px | none | none | `public/style.css` |

The only shadow anywhere is the script's `text-shadow: 0 0 0.12em #000, 0 0 0.3em #000`, and only when the camera is on, to keep text legible over a bright self-view (`public/style.css`). Native views use system shapes.

## 7. Components

### Page buttons (`public/style.css` `#toolbar button`, `public/control.css` `button`)

| Variant | Rest | Hover | Pressed | Keyboard focus | Disabled |
| --- | --- | --- | --- | --- | --- |
| Default | `#2a2a2a` fill, `#3a3a3a` border, `#eee` text | `#353535` fill | not styled | 2px `#ffd84d` ring, 2px offset | not styled |
| Primary (Listen) | `#ffd84d` fill and border, black 600 text | no change (the `.primary` rule comes after `:hover` and wins) | not styled | 2px `#ffd84d` ring, 2px offset | not styled |
| Toggle, off | as Default | `#353535` | not styled | 2px `#ffd84d` ring, 2px offset | not styled |
| Toggle, on (Camera, Mirror, Edit, Status box) | `#4a3f12` fill, yellow border and text | no change (`.toggle.on` outranks `:hover`) | not styled | 2px `#ffd84d` ring, 2px offset | not styled |
| Dialog Done | yellow fill, black 600 text, full width | not styled | not styled | 2px `#ffd84d` ring, 2px offset | not styled |

### Script words (`public/style.css`, `public/control.css`)

| State | Prompter | Control window |
| --- | --- | --- |
| Unread | `#f5f5f5` | `#f5f5f5` |
| Read | `#6b6b6b` | `#6b6b6b` |
| Now | `#ffd84d` text | black text on a `#ffd84d` chip |
| Hover | `rgba(255, 216, 77, 0.18)` background, pointer cursor | same |
| Idle (pointer still 2.5 s) | cursor hidden (`body.idle`) | n/a |
| Keyboard focus | not focusable (words are spans; keys move the cursor instead) | same |
| Stage direction | `#d9a441` italic 0.4em, block or inline; hidden with `body.hide-cues` | `#d9a441` italic 0.7em |

### Sliders, checkboxes, selects, inputs

| Control | Rest | Focus | Disabled | Source |
| --- | --- | --- | --- | --- |
| Range | `accent-color: #ffd84d`, 110px in the toolbar, full width in the panel | 2px `#ffd84d` ring, 2px offset | not styled | both CSS files |
| Checkbox | `accent-color: #ffd84d` (panel) | 2px `#ffd84d` ring, 2px offset | not styled | `public/control.css` |
| Select / number / text input | `#222` fill, `#444` border, 6px radius | 2px `#ffd84d` ring, 2px offset | not styled | both CSS files |
| Editor textarea | `#0b0b0b`, `--line` border | 2px `#ffd84d` ring on its border (offset -1px) | n/a | `public/control.css` |

### Status indicators

| Indicator | States | Source |
| --- | --- | --- |
| Dot (10px) | off `#555`, `.on` green `#3ddc84`, `.busy` yellow, `.err` red `#ff5a5a`; always next to a text status ("Paused", "Connecting…") so color isn't alone | both CSS files, `index.html`, `control.html` |
| Level meter | 80x6px, green fill width = level | `public/style.css` |
| Latency | tabular numbers, `--dim` | both CSS files |
| Offline banner | dark red fill, pink text, yellow link | `public/control.css` |

### HUD and toolbar

| Element | Shown | Hidden |
| --- | --- | --- |
| HUD (status panel) | by default | `body.hide-hud` (H key, Status box toggle) |
| Toolbar | `body.show-toolbar`: on mouse move, opacity 1, slides up 12px | 2.5 s after the last move, unless the pointer is over it (`app.js` `showToolbar`) |
| Camera-only controls | `body.camera-on` | otherwise `display: none` |
| Reading line | by default | `body.hide-line` |

### Native controls (`macos/Sources/Followspot/`)

| Control | Where | Notes |
| --- | --- | --- |
| Menu bar | `AppDelegate.swift` `buildMenus` | Followspot (About, Check for Updates…, Settings… ⌘,, Hide ⌘H, Hide Others ⌥⌘H, Show All, Quit ⌘Q), File (Open Script… ⌘O, Open Recent, Show Scripts Folder, Close Window ⌘W), Edit (Undo ⌘Z, Redo ⇧⌘Z, Cut, Copy, Paste, Select All), View (Control Window ⌘K, Reload Page ⌘R, Enter Full Screen ⌃⌘F), Prompter (Start/Pause Listening Space, Restart R, Previous/Next Word ←/→, Previous/Next Paragraph ↑/↓, Mirror M and Camera C with checkmarks, Bigger/Smaller Text +/−; a `KeyListMenu` that shows the page's keys but never takes them, so typing in the editor stays typing; greyed until the page is up), Model (installed models, VAD toggle, Download Model…, Add Model File…, Show Models Folder), Window (Minimize ⌘M, Zoom, Bring All to Front), Help (Followspot README, Show Server Log) |
| Settings window | `SettingsView.swift` | `TabView` with General (gearshape), Devices (mic), Speech (waveform), Advanced (wrench.and.screwdriver) SF Symbols; each tab a `.formStyle(.grouped)` Form with `Section`s, `Toggle`s, `Picker`s, a `Slider` (camera opacity 5 to 80), `LabeledContent`, and `.caption` `.secondary` hint text under controls |
| Model sheet | `Views.swift` `DownloadView` | Radio-group `Picker` (name · size · installed, caption note below), optional VAD `Toggle`, linear `ProgressView` with caption status, red error text, Cancel (`.cancelAction`) and Download/Use (`.defaultAction`); controls disabled while downloading |
| Status view | `Views.swift` `StatusView` | Large `ProgressView` while busy, `.title2` title, selectable monospaced caption detail in a scroll box, a row of plain `Button`s |
| Alerts | `PrompterWindow.swift` | Unsaved edits: "Save your changes to …?" with Save / Cancel / Don't Save; page `alert()`/`confirm()` become `NSAlert`s |
| Global hotkeys | `HotKeys.swift` | ⌃⌥Space listen, ⌃⌥←/→ word, ⌃⌥↑/↓ paragraph, ⌃⌥R restart; listed as caption text in Settings > General |

## 8. Motion

| What | Duration / easing | Source |
| --- | --- | --- |
| Script scroll to the reading line | per-frame exponential approach (about 1/6 s time constant); snaps with no easing on load, after key jumps, and always under reduced motion | `public/scroll.js` `scrollStep`, `public/app.js` `frame` |
| Word color change (unread, read, now) | `transition: color 0.15s` (default ease) | `public/style.css` `.w` |
| Toolbar show / hide | `opacity 0.2s, transform 0.2s`, 12px slide up; hides 2.5 s after the last mouse move | `public/style.css`, `public/app.js` |
| Coast | display creeps forward at `coast` words/s (default 1.5) after 1.5 s with no match, at most 10 tokens ahead | `public/app.js` |

Nothing else animates: no load animations, no hover motion, no transitions in the control window. Native views use system transitions only.

**Reduced motion:** with `prefers-reduced-motion: reduce` (macOS Reduce Motion), the script snaps to the reading line instead of easing (read every frame, so it applies without a reload) and the toolbar fades without its 12px slide (`public/app.js`, `public/style.css`).

## 9. Do's and don'ts

There is no DECISIONS.md. These come from `CLAUDE.md`, `.claude/rules/` and the code's own comments:

- **Do** keep behavior in `public/`; the Mac app is a thin wrapper and "should need no page changes" (`.claude/rules/macos.md`). A visual change to the prompter goes in `public/style.css`, not in Swift.
- **Do** follow Apple's Human Interface Guidelines for anything in `macos/`: menu bar, standard shortcuts, semantic colors, SF text styles (`.claude/rules/macos.md`).
- **Do** keep the prompter black with light text: it is read through glass in front of a camera.
- **Do** keep yellow for "now" and the primary action only.
- **Do** keep the camera text-shadow: it is what keeps text legible over the self-view.
- **Don't** add a build step, web fonts, runtime dependencies or any network call other than the same-origin whisper server (`CLAUDE.md` Rules).
- **Don't** import from `node_modules` in `public/` (`CLAUDE.md`).
- **Don't** change the app's port casually: the page's saved settings are keyed by origin, so a new port resets them (`.claude/rules/macos.md`).
- **Don't** remove the zero-gain node that routes the recorder worklet to `destination` (`.claude/rules/page.md`).
- **Don't** use `@State` or Swift macros in views: the app builds with the Command Line Tools only, so view state lives in `ObservableObject`s (`.claude/rules/macos.md`).

## 10. Example prompts

1. "Add a 'Hide cues' button to the prompter toolbar in `public/index.html`: a `button.toggle` like Mirror (`#2a2a2a` fill, `#3a3a3a` border, 7px radius; on state `#4a3f12` fill with `#ffd84d` border and text), wired to the existing `showCues` setting in `app.js`. Add the key to the `.keys` hint line in 11px `#8c8c8c`."
2. "Add a 'Countdown' section to the control window's settings panel in `public/control.html`: an uppercase 12px `--dim` `h2` like 'Display', then a `label` row with a range input (`accent-color: #ffd84d`) and a tabular-nums `output`. Keep the panel 300px wide and make sure it still stacks under the script below 720px."
3. "Add a toggle to Settings > General in `SettingsView.swift`: a SwiftUI `Toggle` in the 'Recording' `Section`, with a `.caption` `.secondary` hint line under it, bound to a new `@Published` property on `AppSettings` (an `ObservableObject`, no `@State`). Add a matching menu item in `AppDelegate.swift` so the command is reachable from the menu bar."

## 11. Known gaps

- **Pressed and disabled states are not styled** for page buttons and inputs.
- **Primary and active-toggle hover** do not change at all, so there is no hover feedback on Listen or on a toggle that is on.
- **No light appearance or Increase Contrast variant** for the page; it is dark only by design. The native Status view forces dark.
- **Window titles are fixed** ("Followspot", "Followspot Controls"); the open script shows as the prompter's subtitle (`AppDelegate.swift`), not in the control window.
- **The toolbar shows on mouse move**, and also while a control in it has keyboard focus (Option-Tab in WebKit, or Tab with Full Keyboard Access).
- **Dim text by design**: read words `#6b6b6b` on black (about 3.9:1) and the italic heard line `#777` (about 4:1 on the HUD and panel) are under 4.5:1; key hints were raised to pass.
- **Minimum window sizes** apply to resizing by the user (`contentMinSize`); an accessibility resize ignores them, so they were not confirmed in the running app.
- The Settings window is a SwiftUI `TabView` in a plain `NSWindow`, not a SwiftUI `Settings` scene with a toolbar of panes; how it renders was not captured for this file.
- Checked in the running app (2026-12-08): the Prompter menu items and their keys, Prompter > Mirror flipping the page. Checked in Playwright WebKit: focus rings, key-hint colors, the reduced-motion toolbar. Everything else is read from the code.
