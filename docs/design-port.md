# Design port: from the dark build to the concept kit

The concept kit is the canvas "Doomscroll App — UI/UX Konsept Kiti". This file says what has to change in the app to match it, in the order to do it. Nothing here is implemented yet except where marked done.

Do the device tests S-05, S-01 and S-09 first. If S-05 fails the handoff screen below becomes required.

## 1. Tokens

The values are in `Toll/Theme.swift` (paper, slip, rule, slate added). `slateOnInk` is still the old `muted`.

| Token | Hex | Use |
|---|---|---|
| paper | `#F1F2EE` | Default ground |
| slip | `#FBFBF8` | Receipt cards, plan cards |
| rule | `#C9CCC3` | Hairlines, inactive ladder steps |
| ink | `#10110E` | Text, primary buttons, dark screens |
| slate | `#5E6258` | Secondary text on paper (5.5:1) |
| slateOnInk | `#B4B8AD` | Secondary text on ink |
| signal | `#FF5A1F` | Fills only, with ink text on top |

Signal is never a text or icon colour on paper (2.9:1). Today 28 call sites use `Theme.signal` as a foreground; each one becomes ink on paper screens and stays signal on ink screens.

## 2. Ground per screen

| Ground | Screens |
|---|---|
| ink | Shield, spoken toll, onboarding seal step, emergency open |
| signal | Receipt after a paid toll, week one receipt |
| paper | Everything else, including home, ledger, rules, paywall, reading |

`InkScreen` stays for the ink screens. `PaperScreen` is in `Toll/Kit.swift`; move the other screens to it one at a time.

## 3. Type

Bundle three families (all SIL Open Font License) and register them in `UIAppFonts`.

| Family | Use | Sizes |
|---|---|---|
| Space Grotesk 500/600/700 | Titles, buttons, labels | 38 title, 34 onboarding title, 17 button, 16 row |
| IBM Plex Mono 400/600 | Receipts, numbers, kickers | 14 receipt, 12 kicker (uppercase, tracking 0.1 em) |
| Newsreader 400, 400 italic | Passages, kept lines, the reader's own words | 20 passage, 24 kept line |

Every `.font(.system(..., design: .serif))` title becomes Space Grotesk. Serif stays only for passages and quotes. Use `Font.custom(_:size:relativeTo:)` so Dynamic Type still scales.

## 4. Components to add

1. `ReceiptCard` (done, `Toll/Kit.swift`): slip ground, 18 pt radius, mono rows with a dotted leader between label and value, and a perforation (2 pt dashed rule with a notch on each side cut in the ground colour).
2. `LadderView` (done, drawn for the app's 1 to 8 ladder): the kit shows five bars for 1, 2, 3, 5, 8 pages. Past steps rule, current step signal, future steps dashed outline.
3. `DayStrip` (done, `Toll/Kit.swift`): 24 hour bar. Paid crossings are signal blocks, turn-backs are thin ink ticks.
4. Buttons (done as `InkButton` and `OutlineButton`): primary is ink with paper text, 56 pt tall, 16 pt radius. Secondary is a 1.5 pt ink outline. The signal fill is kept for the single stricter action on ink screens.
5. Illustrations: the six SVGs on the kit's illustration board, exported as PDF vectors into the asset catalog. Use them on welcome, the empty ledger and the lapsed screen only.

## 5. Screens

| Kit board | Status in the app | Work |
|---|---|---|
| 01 Shield | Exists | New tokens only |
| 02 Gate | `TollChoiceView` | Done: paper ground and `LadderView`. Left: ink card for reading, outline card for spoken |
| 03 Read | `ReadingView` | Already paper. Selected line gets a `#FFC9B0` fill instead of the left bar |
| 04 Voice | `SpokenView` | Add the live level bars and the two parsed chips (for, time) |
| 05 Receipt | `AfterOpenView` | Done: signal ground, `ReceiptCard` with the kept line or the spoken reason. Left: next toll row, once the ladder settles at grant time |
| 06 Ledger | `HomeView` + `LedgerView` | Done: both on paper; home shows today's three tiles, `DayStrip`, the next toll with the ladder, and the kept line. Left: merge the two into one tab with the receipts list |
| 07 Rules | `SettingsView` | Done: paper ground. Left: split into Rules (sealed list, pending change card) and Settings |
| 10–13 Onboarding | Welcome, honesty, Screen Time, pick | Done: the four existing steps are on paper. Left: the cost slider, the "what for" step and the seal step. Keep the honesty step |
| 14 Hard paywall | `PaywallScreen` | Paper ground and receipt styling. Structure already matches |
| 15 Week one | Missing | New screen. The system rating prompt is already wired in `HomeView` |
| 16–17 Churn | Missing | Leave flow and lapsed home state |
| 18 Lines | Inside ledger notes | Own tab |
| 19–22 | Missing | Library, apps list, ladder presets, week chart |
| 23 Handoff | Shield banner state | Only needed if S-05 fails |
| 24 Early exit | Ledger line only | Screen with `ReceiptCard` and `LadderView` |
| 25 Emergency | Confirmation dialog | Full screen with the typed sentence |
| 26 Widgets | Out of scope for v1 | Later |

The kit's ladder is 1, 2, 3, 5, 8. The app climbs by one page per crossing up to 8. Pick one before building `LadderView`.

## 6. Sound and haptics (done)

`Toll/Sounds/*.wav` and `Toll/Feedback.swift`.

| Cue | Where it plays | Haptic |
|---|---|---|
| knock | Handoff notification (banner path) | System |
| punch | A toll is paid | Rigid impact |
| stamp | Gate goes up after purchase, emergency open | Heavy impact |
| page | Next page in a reading toll | Soft impact |
| kept | A line is picked | Light impact |
| turned_back | Turn back inside Toll | Success |
| two_left | Bundled, not scheduled yet | Warning |

The files are synthesized placeholders made from the kit's recipes. Replace them with recorded sounds under the same names before a public release. Rules has one switch for sounds.

## 7. Acceptance

- `swift test --package-path TollKit` passes.
- `python3 scripts/check_banned_words.py` passes.
- Paywall snapshots are regenerated and looked at by a person.
- Text on paper and slip is at least 4.5:1. No signal text on paper.
- Every tappable control is at least 44 pt tall.
