# Onboarding v2

The first step of the new flow. Logic only: the look (colours, type, character) is unchanged and comes in a later pull request.

## Order of stages

```
welcome → source → hours → number → demo → honesty → screenTime → pick → paywall → ready
```

New stages are `source`, `hours`, `number` and `demo`. A snapshot saved by an earlier build keeps its stage and carries on from there.

| Stage | Screen | Stores | Step counts |
|---|---|---|---|
| `source` | Where did you hear about Toll? Six answers and Skip | `heardFrom` | `heard_<answer>` or `heard_skipped` |
| `hours` | How much of your day goes to scrolling? A dial from 1 to 8 hours (8 means 8 or more) | `scrollHours`, `scrollBand` | `band_<band>` |
| `number` | The yearly figure from the answer | nothing | none |
| `demo` | One page of the reading toll | `demoDone` | `demo_started`, then `demo_completed` or `demo_skipped` |

Answers and counts stay on the phone, like every other step count. Nothing in this change sends data anywhere.

## The yearly figure

`OnboardingMath.daysPerYear` is hours × 365 ÷ 24, rounded. It uses the hours set on the dial (1 to 8; 8 stands for 8 or more, so the figure is never larger than the answer supports): 15, 30, 46, 61, 76, 91, 106 or 122 days. An answer saved before the dial existed uses the low end of its band.

The paywall headline uses the same figure when an answer exists, and falls back to the standard headline when it does not.

## The trial crossing

`ReadingView(demo: true)` shows one page with the same rules as a real crossing: scroll to the end, hold the last line for a second, wait out the minimum time, keep one line. It needs no Screen Time permission and no subscription. Finishing it opens nothing and writes nothing to the ledger. "Skip this" leaves at any point.

## Trial reminder

`purchaseSucceeded` used to start the reminder and the notification prompt at the same moment. On a first purchase the reminder checked for permission before the prompt had been answered, so it was not scheduled. The prompt now runs first and the reminder is scheduled after it.

## Device checks to add

| ID | Check |
|---|---|
| S-14 | Fresh install: welcome leads to the source question, then hours, then the figure |
| S-15 | The figure matches the dial: 1 hour → 15 days, 3 → 46, 5 → 76, 8+ → 122. The clerk and the day bar change while dragging |
| S-16 | Trial crossing: the button stays off until the end is held and the bar is full; finishing leads to the permission screen; the ledger is empty |
| S-17 | "Skip this" on the figure screen and inside the trial crossing both lead to the permission screen |
| S-18 | After a first purchase with notifications allowed, a pending request `toll.trial.reminder` exists |
| S-19 | Upgrade from the previous build mid-onboarding: the app resumes at the saved stage |

## Not in this change

- New colours, type and character
- A weekly plan
- Sending any counts off the phone

## Measured figure (stage `real`)

After Screen Time is allowed in onboarding, one screen shows what the iPhone itself recorded: average use a day over the last 7 days with any use, and the same figure as full days a year. It sits between `screenTime` and `pick`.

- The number is drawn by the `TollReport` extension (a Device Activity report extension). iOS runs it in a sandbox that can read Screen Time and cannot write to the app group or the network, so the app never receives the value. The paywall headline keeps using the dial answer.
- It is the total for the iPhone, not only the apps behind the gate. The screen says so.
- With no Screen Time history, the screen says there is none and Continue still works.
- Signing: the extension has its own App ID, `com.keremsekerci.toll.report`, which needs Family Controls (Distribution), the app group, and an App Store profile stored as the `PROFILE_REPORT_BASE64` secret. Without it the TestFlight workflow stops before archiving.

| Device check | What to look for |
|---|---|
| S-20 | After allowing Screen Time, the figure appears within a few seconds and is close to Settings › Screen Time for the same week |
| S-21 | On a phone with Screen Time just turned on, the empty line shows and Continue works |
