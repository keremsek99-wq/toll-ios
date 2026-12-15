# Device tests

Run these on a real iPhone with iOS 26.5. The simulator does not exercise Screen Time shields end to end.

Logs: open Toll → Rules → Diagnostics. The same text is the file `diagnostics.log` in the App Group `group.com.keremsekerci.toll`. The shield appearance extension does not write that file. The app, the shield action extension, and the monitor do.

Build number on a TestFlight install comes from the GitHub Actions run number.

| # | Test | How | Success | If it fails |
|---|---|---|---|---|
| S-01 | 15 min reading pass and 5 min spoken pass | Pay a reading toll, then a spoken one. The spoken schedule starts in the past so the monitored interval is still at least 15 minutes and ends 5 minutes from now. | The shield returns within ±60 seconds, 10/10. | If a 5 minute end is not possible, change `TollConfig.spokenPassMinutes` to 15 and rebalance the ladder. |
| S-02 | 04:00 ladder reset | Leave the phone overnight, including one night powered off at 04:00. The monitor uses a repeating 04:00–03:59 schedule. Launch also compares the day key. | The page count returns to 1 for 7 nights, including after the phone was off. | Trust the launch-time date comparison, which is already implemented. |
| S-03 | Early exit | A reading pass registers usage thresholds at 1 through 8 minutes (`includesPastActivity` is false). Try about 5 minutes of use, about 12 minutes, and two short visits whose total crosses 8. | Under 8 minutes writes "used N of 15 min" and the next reading toll drops back to at most 3 pages. 8 or more does not. | Keep the paid line and stop changing the ladder. |
| S-04 | Emergency open | Rules → Open for 1 hour. Restart the phone during the hour. | Shields return at 60 minutes, including after restart. The ledger says the seal was broken. | Launch restores the gate and writes "gate was down · restored". |
| S-05 | Direct handoff | With individual Screen Time authorization, tap Pay in Toll on the shield. The action returns `.openParentalControlsApp`. | Toll opens and the waiting toll is the app you just tried to open, 10/10. | Set `TollConfig.handoffMode` to `.banner` and ship a build. That is path B below. |
| S-06 | Banner handoff | Only after S-05 fails. Allow notifications. Tap Pay in Toll. | A banner appears in under 2 seconds, 10/10, and the shield changes to the second state. | Increase the 0.4 second wait. |
| S-07 | Notifications off | Deny notifications, then (on the banner path) confirm the shield has a single Close button and no dead control. Open Toll from the Home Screen. | The waiting toll is shown. | Adjust the shield subtitle. |
| S-08 | Focus | Repeat the handoff under Sleep and Work Focus. v1 does not request a time-sensitive notification entitlement. | Write down whether the banner arrives. The shield text already tells you to open Toll from the Home Screen. | Keep that fallback copy. |
| S-09 | Gate stays up | Use the phone for 7 days. Each launch compares the shield store with the selection. | No unexpected drops. A drop is written as "gate was down · restored" and the shield is put back. | Treat repeated drops as a product failure. |
| S-10 | Sites | Pick a site in the gate, including one you open in Safari and one you open in another browser. | Safari shows the shield. Record what the other browser does. | Say in the store text that site shields apply in Safari. |
| S-11 | Screen Time turned off | Turn Screen Time access off for Toll in Settings while Toll is in the background, then open Toll. | The ledger says access was off, noticed now. Tokens are cleared and you can pick apps again. | Keep the "noticed" wording. Toll cannot see the moment it was switched off. |
| S-12 | Spoken toll offline | Install the speech model once on the network, then turn on airplane mode. Start a spoken toll. | It transcribes without a network. The only permission prompt is the microphone. There is no separate speech-recognition prompt. | If a second prompt appears, stop and update the privacy screen. |
| S-13 | Open the app you paid for | After a toll, the open screen names the app with the system label and says to go there from the Home Screen. v1 does not call another app's URL scheme. | The instruction is shown, and no button claims to launch the other app. | Keep the Home Screen instruction. |
| S-15 | Sounds | Pay a reading toll with the ringer on, then with silent mode on, then with music playing. | Page, kept and punch sounds play with the ringer on and are muted in silent mode. Music keeps playing. Haptics fire in both. | If music stops, check the audio session category in `Feedback.play`. |
| S-16 | Knock on the banner path | Only with `handoffMode` set to `.banner`. Tap Pay in Toll on the shield. | The banner plays the knock, not the default tone. | iOS falls back to the default sound when it cannot find `knock.wav`. Copy the file to the app's `Library/Sounds` at launch. |
| S-17 | Spoken toll after a sound | Play any sound, then start a spoken toll, finish it, and turn a page in a later reading toll. | Recording works, and sounds play again afterwards. | Check `Feedback.micBusy` and the session category after `SpeechSession.stop`. |

S-14 (Live Activity and widget) is out of scope for v1.
