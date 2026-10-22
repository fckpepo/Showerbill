# Shower cost timer: spec (Pedro, Oct 21, 2026)

Single-purpose iPhone + Apple Watch app. Target: free download + one-time unlock (non-consumable IAP), about US$0.99–1.99.

## Free tier (iPhone only)
- Start/stop a shower on iPhone (also via Siri / App Intents, widget or Live Activity if cheap).
- Billing cycle: the user sets the day of the month their meter is read or the bill arrives, and the cycle resets that day.
- Shows the current shower's time and the total shower time in the current cycle.
- Optional cost setup, always labeled as an approximate estimate:
  - Electric shower: power in W, with 2–3 settings (e.g. verão/inverno) chosen per shower, plus R$/kWh. Cost = W/1000 × hours × price.
  - Gas heater: GLP (botijão, priced per kg from the bottle price, e.g. a 13 kg bottle) or piped gas (Comgás, priced per m³). Ask for the heater's consumption in kg/h or m³/h from its label or manual. Cost = consumption per hour × hours × price.
  - Water (optional): flow in L/min × minutes × R$/m³ (Sabesp).
  - Shows the cost of the current shower and cycle-to-date.

## Paid unlock (one-time, StoreKit 2)
- Apple Watch app: start/stop from the Watch too, with state synced both ways with the iPhone (either device can start or stop). Without the unlock, the Watch app shows a screen asking the user to unlock on the iPhone. The entitlement is checked via StoreKit on the watch, with no server.
- Statistics: averages, cycle history, charts.
- Internal ranking of showers and achievements, e.g. "10% faster than your monthly average", "longest shower of the period", streaks.
- Restore purchases.

## Platform and constraints
- iOS 27 + watchOS, SwiftUI, SwiftData, WidgetKit/complication, App Intents, WatchConnectivity.
- Pedro sideloads with a free account (Signulous re-signing; ad-hoc sign the .ipa so it keeps its App Group). Test the IAP with a StoreKit configuration file. The App Store needs a paid dev account later.
- iPhone 16 Pro on iOS 27.0.1; Mac mini machineId 4d92aa4a-dd8d-43b6-98dc-e6a398b6eec6 (only online when the Grok Bot app is open).

## Design
- Use Mobbin for references (timer, utility, energy and usage apps; Apple Watch screens). Free account on the shared box browser, logged in as mietto@mail.grokbot.com. The login is a code emailed to that inbox, which Norte can read, so ask Norte for a code if it logs out. The free tier is limited: no search, max 3 collections.
- Native look: SF Symbols, system fonts and colors, Apple HIG. Polished, minimal.
