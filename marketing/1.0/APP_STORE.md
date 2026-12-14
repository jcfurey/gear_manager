# Shutter Manager 1.0.0 in App Store Connect

The [English (U.S.) draft](https://appstoreconnect.apple.com/apps/6846948156/distribution/ios/version/inflight)
uses build 1 and manual release. It is still in Prepare for Submission. The private review
contact lives only in App Store Connect. TestFlight uses the Personal Devices internal group.

The text fields live in the `.txt` files next to this one. `Tools/ci/check_conventions.py`
checks their lengths. The first release has no What's New field.

## Text

| Field | File | Limit |
|---|---|---|
| Name | `name.txt` | 30 |
| Subtitle | `subtitle.txt` | 30 |
| Promotional text | `promotional_text.txt` | 170 |
| Keywords | `keywords.txt` | 100 |
| Description | `description.txt` | 4000 |
| What's New | `whats_new.txt` | 4000 |
| App Review notes | `review_notes.txt` | 4000 |
| TestFlight beta description | `beta_description.txt` | 4000 |
| TestFlight What to Test | `what_to_test.txt` | 4000 |

Keywords leave out the words already in the name and subtitle, which App Store search uses anyway.

## App information

| Question | Answer |
|---|---|
| Primary category | Photo & Video (matches `LSApplicationCategoryType`) |
| Secondary category | Utilities |
| Price | Free |
| Age rating | 4+: answer "None" or "No" to every question. Marketplace searches open in Safari, so there is no in-app web browsing. |
| Content rights | The app shows product details from UPCitemdb after a barcode scan. Answer as your agreement with UPCitemdb allows. |
| Sign-in required | No. Leave the demo account empty. |
| Export compliance | No non-exempt encryption (`ITSAppUsesNonExemptEncryption` is `NO`). |
| Copyright | 2026 Furey Labs |
| Privacy policy URL | https://jcfurey.github.io/shutter-manager-site/privacy.html |
| Support URL | https://jcfurey.github.io/shutter-manager-site/support.html |
| Marketing URL | https://jcfurey.github.io/shutter-manager-site/index.html |
| TestFlight feedback email | `jcfurey@furey-labs.com` |

The [public site repository](https://github.com/jcfurey/shutter-manager-site) contains only
the static site. Keep the policy and support pages in sync with `docs/PRIVACY.md` and
`docs/SUPPORT.md` in this project.

## App Privacy

Answer **Data Not Collected**. Apple counts data as collected when it leaves the device and is
kept longer than it takes to answer the request. This app:
- stores the library on the device and in the user's own private iCloud database, which the
  developer can't read;
- sends a scanned barcode's number to UPCitemdb, in real time, to look up the product;
- sends map searches and picked points to Apple Maps;
- with the cloud forecast turned on, sends the place's position, rounded to about a kilometre, to
  Apple Weather (WeatherKit). Apple's guidance is that you don't declare data Apple collects, and
  the app keeps no forecast past the session;
- has no analytics, ads, crash reporting SDK, account or server.

If you ever add analytics or a server, this answer has to change before that version ships.

## In-app purchases

Three consumables, matching `ShutterManager.storekit` (a unit test checks the file against the
app's `TipProduct` list):

| Product ID | Reference name | Price | Display name | Description |
|---|---|---|---|---|
| `jcameronfurey.shuttermanager.tip.small` | Small Tip | 0.99 USD | Small Tip | A small thank-you for Shutter Manager. |
| `jcameronfurey.shuttermanager.tip.medium` | Medium Tip | 2.99 USD | Medium Tip | A medium thank-you for Shutter Manager. |
| `jcameronfurey.shuttermanager.tip.large` | Large Tip | 4.99 USD | Large Tip | A large thank-you for Shutter Manager. |

Family Sharing stays off. Each needs a review screenshot of Settings → Tip Jar, and the three go
in for review with the 1.0 build.

## Creative assets and screenshots

Use `header/shutter-manager.png` (3840 × 1646) for the product page and
`search/shutter-manager.png` (3840 × 2560) for search results. Both center the sunrise
in the lens. The store galleries are the ten numbered PNGs in each device folder.
See the [artwork instructions](../README.md) for the offline preview and capture workflow.

| Order | View | Caption |
| --- | --- | --- |
| 01 | Gear detail | Keep tabs on your gear |
| 02 | Sun & Moon | Time the golden hour |
| 03 | Light Meter | Dial in exposure |
| 04 | Shoot packing | Pack with a checklist |
| 05 | Inventory | Track your kit’s value |
| 06 | Depth of Field | Check depth of field |
| 07 | Milky Way | Find a dark night |
| 08 | Shoots | Plan your next shoot |
| 09 | Film Rolls | Log each roll of film |
| 10 | Tools | 13 tools for the field |

Apple lists the supported [screenshot sizes](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
and [artwork safe areas](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications/).
