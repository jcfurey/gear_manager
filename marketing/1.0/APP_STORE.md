# Shutter Manager 1.0.0 in App Store Connect

The [English (U.S.) draft](https://appstoreconnect.apple.com/apps/6846948156/distribution/ios/version/inflight)
uses build 2 and manual release. It is still in Prepare for Submission. The private review
contact lives only in App Store Connect. Both builds are available in the
[Personal Devices internal group](https://appstoreconnect.apple.com/teams/7dd92231-0291-4447-9856-d4d9b3594343/apps/6846948156/testflight/groups/ad887b51-fcae-437a-9258-6b1d8681f2bb).
Use 1.0.0 (2) for testing. Its scanner waits for an explicit choice before looking up a number.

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
| Download price | Free in all 175 countries or regions. The US base price is $0.00. |
| Age rating | Apple calculated 4+ with regional equivalents. No override or Made for Kids designation. |
| Content rights | Confirm permission to display product details and third-party images from barcode searches before completing this declaration. |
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

The [policy](https://jcfurey.github.io/shutter-manager-site/privacy.html) is live. The
App Store privacy label is a separate declaration. Before publishing it, check
[Apple's definition of collection](https://developer.apple.com/app-store/app-privacy-details/)
against the actual services in the build, including third-party retention.

- The library stays on the device and in the user's private iCloud database. The developer
  has no app server, analytics or advertising SDK.
- **Use This Code**, manual entry and QR labels work without a network lookup. **Look Up
  Product** sends the displayed UPC or EAN to the UPCitemdb trial endpoint. **Load Product
  Photo** requests a photo from the displayed host.
- The [UPCitemdb privacy policy](https://www.upcitemdb.com/privacy) describes request
  logs that can include IP addresses. Verify the trial endpoint's retention and what
  photo hosts retain before choosing a privacy label. Confirm the right to display
  the returned data and photos and to copy details to a user's gear library under the
  [UPCitemdb terms](https://www.upcitemdb.com/terms) and any other applicable license.
- Apple Maps receives place searches and picked points. If the user enables forecasts,
  WeatherKit receives a location rounded to roughly a kilometre. Forecasts last for the session.

## In-app purchases

Three consumables, matching `ShutterManager.storekit` (a unit test checks the file against the
app's `TipProduct` list):

| Product ID | Reference name | Price | Display name | Description |
|---|---|---|---|---|
| `jcameronfurey.shuttermanager.tip.small` | Small Tip | 0.99 USD | Small Tip | A small thank-you for Shutter Manager. |
| `jcameronfurey.shuttermanager.tip.medium` | Medium Tip | 2.99 USD | Medium Tip | A medium thank-you for Shutter Manager. |
| `jcameronfurey.shuttermanager.tip.large` | Large Tip | 4.99 USD | Large Tip | A large thank-you for Shutter Manager. |

The [three draft products](https://appstoreconnect.apple.com/apps/6846948156/distribution/iaps)
use the United States as the price base. All 175 countries or regions are selected for each.
Apple shows each product in Prepare for Submission. Each has English (U.S.) copy and a private
Settings → Tip Jar screenshot from the local StoreKit configuration. The review notes explain
that tips are optional and unlock no features.

Apple lists the Paid Apps agreement as active. Check the
[sandbox requirements](https://developer.apple.com/help/app-review/before-submitting-for-review/configure-in-app-purchases/)
and test all three tips on a device before attaching them to a future review.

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
