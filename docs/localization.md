# Interface languages

Nightwatch supports English and Simplified Chinese (`zh-Hans`). Select **Settings → App → Language**, or use the
language picker on the first-run welcome screen. Options are **Follow System**, **English**, and **简体中文**.

- The selection takes effect immediately in the popover and all app windows. Changing language rebuilds view presentation
  state (for example, a selected target page or an open sheet may close), but keeps saved settings and favourites.
- `nightwatch.interfaceLanguage` in the app's UserDefaults persists the selection on this Mac. It is not part of the
  observing configuration and does not sync through iCloud. Unknown stored values fall back to Follow System.
- Follow System selects the first supported language in macOS's preferred-language list. Simplified Chinese includes
  `zh-Hans`, mainland China and Singapore; unsupported languages fall back to English. Traditional Chinese is not translated.
- Generated descriptions are recomputed from the cached primary forecast after switching. The language-change recomputation
  does not deliver notifications or advance notification state. Existing delivered notifications keep their old text.
- Signed builds include the resolved language in widget snapshots, so widget captions and stale-forecast messages agree with
  the app even though the widget runs in a different process. Older snapshots without this field still decode.
- Place names entered by the user, catalogue identifiers, telescope/filter brand names, star and constellation proper names,
  and external source names are retained. macOS permission dialogs follow the system's language; OS/network error descriptions
  and Siri/Shortcuts command metadata can still follow the system or remain English.

## Translation implementation

`Sources/SkyCore/Localization.swift` provides shared lookup and interpolation, used by the app, widget and generated copy.
English source text is the key and the fallback. `Sources/SkyCore/Resources/Localization/zh-Hans.json` holds Chinese values;
SwiftPM already copies the `Resources` directory into SkyCore's bundle, including in Xcode app builds.

```swift
Text(L10n.text("Settings"))
Text(L10n.format("Back to \(site.name)"))
```

The latter looks up `Back to {0}`. Numbered arguments can be reordered by translators. Values are substituted in a single
pass: user text such as `Home {1} 50%` is neither translated nor treated as another placeholder. Unknown keys use English.
For existing `String(format:)` call sites, translate the format string and keep every printf argument and its type intact.

**Never translate storage keys, raw enum values, resource paths, CSV headers or identifiers.** Canonical target type names
are also used by visibility and filter-selection rules; these remain English internally and are translated at presentation.
The tests cover catalogue identity, target classification, event identity, search, scoring and window invariance.

`InfoPlist.strings` under `Sources/Nightwatch/Resources/{en,zh-Hans}.lproj` supplies system-language location-permission copy.
These resources are included by the app's existing XcodeGen source folder.

## Upstream refresh (October 2026)

The photographic interface, forecast refusal/fallback messages, network-use panel, revised location/privacy copy,
Moon facts, warning chips and switch accessibility values are translated. Telescope maker/model identifiers and network
endpoint names stay canonical; generic camera headings are translated only for display. Widget score dials keep the app's
language in both the compact and full layouts. The English and Chinese location-permission resources match the revised
purpose statement in `Info.plist`.

## Upstream refresh (November 2026)

Merged the universal app release (Mac 1.7.4, iPhone and iPad 1.0.3). The Mac interface and its widget keep their Chinese
translation through the new suggestion rows in Tonight's plan, the finish-by chart footer, "which way to look" at a target's
best moment, rain and haze lines, the peak wording on meteor showers, and the redesigned small and medium widgets. The
iPhone and iPad screens and their App Store listing are still English upstream; this branch does not translate them yet.
Siri and Shortcuts metadata follow the system language, as noted above, while the Spotlight summary Nightwatch indexes for
Siri is translated.

## Upstream refresh (late November 2026)

Merged Mac 1.8.0 and iPhone 1.1.0. On the Mac: the new Pluto, Ceres and Earth–Moon Lagrange points, Sharpless nebulae, the
week's highlights, a search card for a target that is not up tonight, the new telescope presets (Vaonis, Unistellar and
Celestron Origin) with their shooting tips, the telescope menu shared by Settings and the welcome, alert age, the haze and rain
lines, and the new Numbers-guide entries are translated. Canonical catalogue type names (`Catalog.typeNames`) decide a
target's filter tip and are never translated in the code path: they are translated at presentation only. Search keywords
("tonight", "plan") and network identifiers stay English. The iPhone and iPad app remains English upstream.

## Menu-bar stars (this branch)

When **Show solid stars in the menu bar when tonight is clear** is on in Settings › App, the menu-bar icon is a group of three
solid stars while the plan has a clear window in darkness and the forecast is not stale; otherwise it keeps the usual star,
star-in-circle or crossed-out star. The setting stays on each Mac, like the text size. Its two strings are translated.

## Menu-bar greeting (this branch)

When the observing window opens (the clear window's start, less the half hour the menu bar counts as "tonight"), the
menu-bar icon gives one salutation: three solid stars that rock, swell and hop for about a second, then land still. It
runs whether or not **Show solid stars** is on, and Reduce Motion turns it off. Nothing new is said, so there are no new
strings: the greeting is movement only, and VoiceOver reads the same sentence as before.

## Verification

```sh
node scripts/check-localization.mjs
scripts/test.sh
```

The dependency-free Node check rejects duplicate keys, missing literal references, and changed numbered/printf placeholders.
`LocalizationTests.swift` covers language resolution, persistence, fallback, argument reordering, language switching, model
invariants and backwards-compatible widget snapshots. Task-local overrides keep these tests independent of other tests and
of the saved user preference. CI runs both the resource check and the test suite before building the app.

Manual acceptance on a Mac with a built application:

1. In the welcome screen, choose 简体中文; finish setup and reopen the app to verify persistence.
2. In 设置 → 应用 → 语言, select English, then 简体中文, then Follow System. Check already-open windows and the menu-bar popover.
3. Check settings pickers, tooltips, target/category search, detail pages, plan, week, dark sites, horizon/photo sheets,
   shooting tips, and the numbers guide. Try a site name containing braces, percent signs and Chinese characters.
4. Confirm dates change language but times remain in the observing site's time zone. Check Moon illumination and plan order.
5. On a signed build with widgets, switch the app language and wait for WidgetKit to reload. Verify all three widget sizes.
6. Check Standard/Large/Extra large text sizes for clipping. System dialogs and third-party content are not controlled by
   Nightwatch's in-app language picker.
