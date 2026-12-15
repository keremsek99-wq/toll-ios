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
| `hours` | How much of your day goes to scrolling? Four bands | `scrollBand` | `band_<band>` |
| `number` | The yearly figure from the answer | nothing | none |
| `demo` | One page of the reading toll | `demoDone` | `demo_started`, then `demo_completed` or `demo_skipped` |

Answers and counts stay on the phone, like every other step count. Nothing in this change sends data anywhere.

## The yearly figure

`OnboardingMath.daysPerYear` is hours × 365 ÷ 24, rounded. It uses the low end of the chosen band (1, 3, 5 or 7 hours), so the figure is never larger than the answer supports: 15, 46, 76 or 106 days.

The paywall headline uses the same figure when an answer exists, and falls back to the standard headline when it does not.

## The trial crossing

`ReadingView(demo: true)` shows one page with the same rules as a real crossing: scroll to the end, hold the last line for a second, wait out the minimum time, keep one line. It needs no Screen Time permission and no subscription. Finishing it opens nothing and writes nothing to the ledger. "Skip this" leaves at any point.

## Trial reminder

`purchaseSucceeded` used to start the reminder and the notification prompt at the same moment. On a first purchase the reminder checked for permission before the prompt had been answered, so it was not scheduled. The prompt now runs first and the reminder is scheduled after it.

## Device checks to add

| ID | Check |
|---|---|
| S-14 | Fresh install: welcome leads to the source question, then hours, then the figure |
| S-15 | The figure matches the band: 1–2 → 15 days, 3–4 → 46, 5–6 → 76, 7 or more → 106 |
| S-16 | Trial crossing: the button stays off until the end is held and the bar is full; finishing leads to the permission screen; the ledger is empty |
| S-17 | "Skip this" on the figure screen and inside the trial crossing both lead to the permission screen |
| S-18 | After a first purchase with notifications allowed, a pending request `toll.trial.reminder` exists |
| S-19 | Upgrade from the previous build mid-onboarding: the app resumes at the saved stage |

## Not in this change

- New colours, type and character
- A weekly plan
- Sending any counts off the phone
