# Shutter Manager store artwork

The [1.0.0 listing](1.0/APP_STORE.md) uses English (U.S.) copy, ten captions, three sets of
real app screens and two illustrations. The scripts follow Cam’s Axe Manager’s capture and
print workflow. All the drawings, captions and sample data for this app live here.

## Inspect the saved release

From the repository root, use Node.js 22 or newer. No npm packages, network access,
simulator or image renderer are needed to check the saved files and make the preview.

```sh
node marketing/1.0/artwork/verify.mjs
node marketing/1.0/artwork/preview.mjs
```

Open `build/shutter-manager-release/1.0/listing-preview.html` in a browser. Pick a screen
size and select any screenshot to enlarge it. Use the arrow keys to browse and Escape to
close. Expand **Search results artwork** for the second composition. All images are embedded.
Only the two links to the public site need a connection.

## Change the artwork

The renders use Node.js, Avenir Next Bold on macOS, and `rsvg-convert` from librsvg. The
1.0.0 set was rendered with librsvg 2.63.4. Font or renderer changes can alter line lengths
and checksums. The verifier works on a fresh checkout without these dependencies.

1. Edit `1.0/artwork/camera.mjs` for the vector camera, its reflected sunrise and the
   aperture symbol. `print.mjs` composes the header, search art and fictional Northwind
   camera image. Run `node marketing/1.0/artwork/print.mjs` after an illustration change.
   If Northwind changes, capture the app again before laying out the screenshots.
2. Edit `1.0/artwork/lineup.mjs` for captions, display order and colors. Attachment IDs stay
   fixed when the order changes. `gallery.mjs` builds the frames around the actual app views.
3. Render and inspect the proof sheets. Pass `--proof` for a layout check without replacing
   the upload PNGs. A device name such as `ipad-13` limits the render to that set.

```sh
node marketing/1.0/artwork/gallery.mjs
```

Open the three `*-proof.png` files under `build/shutter-manager-release/1.0/`. Check the
captions, screen edges and status bars. That folder also holds individual proofs and
editable SVGs. Each SVG embeds just one bitmap, the original XCTest capture.

4. After reviewing changes, update the release manifests, then verify and rebuild the preview.

```sh
node marketing/1.0/artwork/verify.mjs --write
node marketing/1.0/artwork/verify.mjs --embedded
node marketing/1.0/artwork/preview.mjs
python3 Tools/ci/check_conventions.py
```

`--write` and `--embedded` check that each embedded PNG matches its source capture by
SHA-256. The default check verifies all saved PNG dimensions, RGB format, unique hashes,
display order, capture provenance and text limits against the saved manifests.

## Capture the app again

In GitHub, open **Actions → CI → Run workflow**, choose the branch and tick **screenshots**.
Download the three artifacts and replace the corresponding device folders inside
`marketing/1.0/captures/`. Each folder contains ten original PNGs and `capture-manifest.json`.
Use the artwork steps above to rebuild the store files.

| Artifact | Simulator in CI | Portrait pixels |
| --- | --- | --- |
| `screenshots-iphone-6.9` | iPhone 17 Pro Max | 1320 × 2868 |
| `screenshots-iphone-6.3` | iPhone 17 | 1206 × 2622 |
| `screenshots-ipad-13` | iPad Pro 13-inch | 2064 × 2752 |

- `ShutterManager/Utilities/ReleaseScreenshotData.swift` seeds a fictional library with
  cameras, lenses, film, shoots around the capture date and a place at Mesa Arch.
  The local time, dates and sky graphs can change between runs.
- `ShutterManagerUITests/ReleaseScreenshotTests.swift` passes the illustrated camera from
  the UI test bundle through the real gallery. The test captures English screens in
  dark mode with the status bar set to 9:41. Both Swift files require `DEBUG` and
  `RELEASE_SCREENSHOTS`. Seeding also requires `-uiTestInMemory` and `-releaseScreenshots`.
- The `screenshots` job in `.github/workflows/ci.yml` includes the commands for a local run.
  `export-screenshots.py` checks every named attachment before writing the set. It rejects
  missing or repeated captures, incorrect pixel sizes and transparency.

Use the numbered files directly under `1.0/iphone-6.9/`, `1.0/iphone-6.3/` and `1.0/ipad-13/`
for the store. The upload artwork is in `1.0/header/` and `1.0/search/`. Publishing and
submitting for review are separate manual actions. These scripts only make local files.
