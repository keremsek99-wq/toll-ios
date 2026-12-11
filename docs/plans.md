# Plans on the paywall

The paywall shows up to two cards: the yearly plan, and one shorter plan.

| Product ID | Period | Trial | In the code |
|---|---|---|---|
| `com.keremsekerci.toll.annual` | 1 year | 7 days free | Always the first card |
| `com.keremsekerci.toll.monthly` | 1 month | none | Second card, if the product exists |
| `com.keremsekerci.toll.weekly` | 1 week | none | Second card, if the product exists. Wins over monthly when both exist |

## How the plan test is switched

There is no flag in the code. The app asks the App Store for all three products and shows the ones that come back.

| Products live in App Store Connect | Paywall shows |
|---|---|
| Yearly only | One card |
| Yearly + monthly | Yearly and monthly |
| Yearly + weekly | Yearly and weekly |
| All three | Yearly and weekly |

To end a test, remove the shorter product from sale. People who already bought it keep their access: every product in `TollConfig.subscriptionProductIDs` counts as an active subscription.

The "SAVE n%" badge on the yearly card is worked out from the live prices: yearly against 12 months or 52 weeks. It is hidden under 20%.

## Step counts

`plan_selected_annual`, `plan_selected_monthly`, `plan_selected_weekly`, and the matching `cta_tapped_…` and `purchase_ok_…` counts. They stay on the phone.

## App Store Connect: adding the monthly or weekly product

Menu names in App Store Connect change from time to time; the steps are what matter.

1. Open the Toll app record, then its subscriptions.
2. Use the existing subscription group, the one that holds the yearly plan. All Toll plans must sit in one group, so a person can hold only one of them at a time and can move between them.
3. Create a subscription in that group.
   - Product ID: exactly `com.keremsekerci.toll.monthly` or `com.keremsekerci.toll.weekly`. It cannot be changed later.
   - Duration: 1 month or 1 week.
4. Set the price. Apple fills in the other countries from the base price; check Türkiye and the euro countries by hand.
5. Do not add an introductory offer. The 7-day trial belongs to the yearly plan only; the paywall text says "Billed today. No free trial." for the shorter plan.
6. Add the display name and description for each language the app supports. The display name is what the card shows.
7. Order the plans inside the group: yearly highest, then monthly, then weekly. This decides what counts as an upgrade.
8. Add the review screenshot (the paywall with that plan selected) and a review note.
9. A first subscription has to be submitted with an app version. Later ones can be submitted on their own.

Prices are a business decision and are not set here.

## Trying the weekly card on a simulator

`Toll/Products.storekit` has the yearly and monthly products only. To see the weekly card locally, add a weekly entry to that file in Xcode (same group, `P1W`). It is left out on purpose so the default local run matches what is live.

## Not done

- No paywall snapshot test for the weekly card yet. The snapshot fixtures cover yearly and monthly.
- Not run on a device or against the sandbox.
