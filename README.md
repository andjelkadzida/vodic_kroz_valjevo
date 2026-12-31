# VApp - Vodic kroz Valjevo

Android, iOS, and web application "VApp - Valjevo Tour Guide"

## Description

We have developed a unique tour guide application that caters to the needs of blind people. The app comes equipped with cutting-edge accessibility features that ensure a seamless experience for visually challenged users. One of the most impressive features of the app is its text-to-speech functionality, which makes it incredibly easy for users to access the information they need. The app supports multiple languages which makes it the perfect travel companion for people from different parts of the world.

<ul>Supported languages:
<li>Serbian (Latin script)</li>
<li>Serbian (Cyrilic script)</li>
<li>English</li>
<li>German</li>
</ul>

On iOS, requested text-to-speech continues to play when the Silent switch is
on. Speech follows the device's media volume and audio route, and mixes with
other audio. Android speech uses the device's default speech engine; if the
media volume is zero, the system volume panel is shown.
Stop is available while speech starts or plays. Pause is available once the
utterance is submitted, even before speech starts; Resume continues it when
paused. If the speech engine cannot pause or resume, the app reports the
failure. Changing the app language stops speech in the previous language;
switching between the Serbian Latin and Cyrillic scripts keeps the current
narration running and its Pause and Resume controls available.
Speech uses the installed voice for the selected language. If Serbian is
unavailable, an installed related-language voice can be used instead; Cyrillic
text is converted when needed. When no suitable voice is installed, a dialog in
the app's language explains where to install one and, on Android, can open the
voice settings.
Building requires Flutter 3.50.1 or newer; iOS uses Flutter's Swift Package
Manager integration (`flutter config --enable-swift-package-manager`).

## Launch splash

The Android and iOS launch screens and the Flutter loading screen use the app
icon on a white or dark background following the device appearance. The Flutter
loading screen restores the app's saved appearance; the native launch screen
appears before Flutter can read that preference and follows the device setting.
Native resources are generated from
[flutter_native_splash.yaml](./flutter_native_splash.yaml) with:

```powershell
dart run flutter_native_splash:create
```

If the icon changes, update the two splash images referenced by that
configuration before regenerating. The Android 12 image has extra padding to
keep the icon inside the system's circular mask.

## Back4App data

The guide reads its content and photos from Back4App. Guide data is cached only
in memory for five minutes and can be reused during a temporary connection
loss; the refresh button fetches it again. Photos that have not yet been
loaded still require a connection. The old SQLite data is no longer used. The
app logo and screen backgrounds remain bundled, while guide photos load from
HTTPS URLs on demand.

When no network interface is available, failed or pending online content shows
an offline message with settings and retry controls. Cached guide data remains
available, and failed reads and photos retry when the device reports a
connection has returned. A connected Wi-Fi network does not guarantee internet
access, so a failed request in that case shows a separate request-failure
message. Android can
open wireless settings; on iOS, use Settings or Control Center to enable Wi-Fi
or mobile data. An unsent bug report remains in the form and is not submitted
automatically.

Bug reports show the detected operating system, device model, and OS version as
read-only values. When detection fails, reports can still be submitted and
unavailable values are omitted. Available values are saved as strings in the
Back4App `BugReport` fields `operatingSystem`, `deviceModel`, and
`operatingSystemVersion`. Configure these as optional String fields.
Android-compatible HarmonyOS devices are reported as Android when the runtime
identifies them as Android.

1. Create a Back4App application and add only its public client settings to a
   local `.env` file in the project root:

   ```dotenv
   KEY_APPLICATION_ID=your-application-id
   KEY_CLIENT_KEY=your-client-key
   KEY_PARSE_SERVER_URL=https://parseapi.back4app.com/
   ```

   The whole `.env` file, including comments, is bundled into the app and can
   be extracted from the APK or IPA. **Never put a master key or any other
   secret in `.env`.** The app rejects unexpected or invalid entries at
   startup, but that check cannot remove anything already included in a build.
   The file is ignored by Git.

2. From the project root, install dependencies with `flutter pub get`.
3. The app does not need `MASTER_KEY`. Keep it outside `.env` and the app
   bundle, for example in the ignored `.env.admin` file or a secret manager.
   Rotate it in Back4App if it was included in a previously published build.
4. In Back4App, allow public **Find** and **Get** access to the six guide
   classes and keep public writes disabled. The separate `BugReport` class
   needs its own permissions for submitting reports. Manage guide content
   through the Back4App dashboard; the app only reads it.
5. Run the app:

   ```powershell
   flutter run
   ```

The Back4App class and field names are case-sensitive:

| Class             | Required content fields                                                                                             |
| ----------------- | ------------------------------------------------------------------------------------------------------------------- |
| `SightsPage`      | `title_*`, `description_*`, `sight_image_path`, `sight_image_path2`, `sight_image_path3`, `latitude`, `longitude`   |
| `Sports`          | `title_*`, `description_*`, `sport_image_path`, `sport_image_path2`, `sport_image_path3`, `latitude`, `longitude`   |
| `Parks`           | `title_*`, `description_*`, `park_image_path`, `park_image_path2`, `park_image_path3`, `latitude`, `longitude`      |
| `HotelsPage`      | `title_*`, `hotel_image_path`, `hotel_image_path2`, `latitude`, `longitude`, `website`, numeric `noStars`           |
| `RestaurantsPage` | `title_*`, `restaurant_image_path`, `restaurant_image_path2`, `restaurant_images_resource`, `latitude`, `longitude` |
| `AboutCityPage`   | `legend_title_*`, `legend_description_*`, `history_*`, `about_city_image_path`                                      |

For each `*`, provide `en`, `de`, `sr`, `sr_Cyrl`, and `sr_Latn` fields.
Guide image fields are strings containing HTTPS URLs, not Parse File objects.
`AboutCityPage` has one record per legend; its
`history_*` and image values should be kept consistent across those records.
The app uses each Parse `objectId` for detail navigation; `sourceId` is not
required for new records.

The interface supports phones, foldables, and tablets in portrait and landscape,
including resizable windows and large system text. When a hinge or a
half-open fold divides the display, the app uses the largest unobstructed
pane; it uses the full window when the display is flat and unobstructed.
On very narrow panes, navigation moves into a labeled menu so its touch targets
remain at least 48 logical pixels.
To run the responsive, cache, and regression tests:

```powershell
flutter test
```

## Web deployment

The GitHub Pages workflow builds the Flutter web app at
`https://andjelkadzida.github.io/vodic_kroz_valjevo/app/` and includes the
existing `docs/` site in the same deployment, preserving the terms and privacy
pages at their current URLs. Set **Settings > Pages > Build and deployment >
Source** to **GitHub Actions** before the first deployment; the workflow
publishes both the docs and the app together.

To load Back4App data, add the `KEY_APPLICATION_ID` and `KEY_CLIENT_KEY`
repository Actions secrets. `KEY_PARSE_SERVER_URL` is optional and defaults to
`https://parseapi.back4app.com/`. These values are included in the public web
build, so only use the public client settings; never use a master key. Without
the two required values, the workflow still builds the app with placeholders,
but it cannot load remote data.

## Accessibility

Open **Settings** (the gear next to the info button) and choose **Theme**:
**Use system setting**, **Light**, or **Dark**. The choice is saved on the device
and updates the current screen and open dialogs without resetting navigation.
System is the default on Android and iOS.

On narrow screens the toolbar buttons can move below the title. Long titles can
scroll without shrinking the text. In Settings, the choices scroll at large text
sizes, and the Close button stays visible.

### Accessibility Nutrition Labels

Apple requires all common tasks to work with a feature before declaring support.
The current implementation and automated checks provide evidence, not device
certification:

| Feature                           | Current evidence / remaining verification                                                                                                                                                                                |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| VoiceOver                         | Labeled controls and semantic actions; manually verify reading order, images, forms, announcements and every common task on iPhone and iPad. Android equivalent: TalkBack.                                               |
| Voice Control                     | Buttons replace map/gallery gestures; manually verify Show names/numbers, voice activation, scrolling, dictation and editing. Some existing semantic labels differ from visible text.                                    |
| Differentiate Without Color Alone | Selection checkmarks, radio shapes, icons and status/error text supplement colors; verify common tasks in grayscale.                                                                                                     |
| Larger Text                       | Responsive tests exercise 200% and 300% text, including localized theme choices; verify native Dynamic Type and Android font scaling.                                                                                    |
| Dark Interface                    | System and saved Light/Dark overrides, adaptive surfaces, photo scrims and dark native splashes; verify startup, dialogs and online content on devices.                                                                  |
| Sufficient Contrast               | Palette checks and widget contrast guidelines pass in light/dark samples; verify all control states, real content, Bold Text, Increase Contrast and Reduce Transparency.                                                 |
| Reduced Motion                    | Decorative Lottie animations stop; carousel paging, page navigation, and the Settings and App Info dialogs avoid animation with Reduce Motion enabled. Verify photo zoom and remaining framework transitions on devices. |
| Captions                          | Narrated guide content is also available as readable text. Apple permits transcripts for audio-only content; assess that equivalence before claiming this label. There is no video-caption player.                       |
| Audio Descriptions                | Not applicable to the current content: there is no informational video or described-video track. Reading guide text aloud is not this label.                                                                             |

Evaluate browsing guide lists/details, reading city facts/history/legends,
maps and external navigation, photos, speech controls, first launch/language
selection, theme, and submitting a bug report (including the file picker,
validation and network errors) on each supported device. Do not mark unverified
features as supported solely because the automated tests pass. See
[Apple's criteria](https://developer.apple.com/help/app-store-connect/manage-app-accessibility/overview-of-accessibility-nutrition-labels).

The app targets WCAG 2.2 AA and Android/iOS accessibility guidance. It offers
labeled controls, an accessible list alternative for hotel and restaurant maps,
buttons for map and photo navigation, zoom and panning, explicit speech
start/stop controls for descriptions and individual city facts, and support for
reduced motion. City fact values and units are spoken in the selected language.
Text-to-speech can work without a network connection when an appropriate device
voice is installed.

The automated tests cover touch-target sizes, semantic labels, text contrast,
keyboard actions, and responsive layouts up to 300% text scaling. Before each
release, manually check on Android and iOS:

- Use TalkBack and VoiceOver to verify reading order, control names, loading
  and error announcements, language selection, fact pronunciation, and the
  read/stop actions.
- Navigate with an external keyboard and switch control, checking visible
  focus, forms, dialogs, maps, and galleries without dragging or pinching.
- Check portrait and landscape with large system text and magnification; verify
  that content reflows and controls remain visible and reachable.
- On a foldable device or emulator, open and close the device, change its
  posture and window size, and check navigation, dialogs, maps, and forms with
  the keyboard visible.
- Check reduced-motion settings and contrast, including text on photos and
  focused, selected, and disabled controls.
- Test network loss, photo retry, and speech without internet when a suitable
  offline device voice is installed. Include users of assistive technology.

Automated checks alone do not establish or certify WCAG conformance.

## Android 16 KB page sizes

The Android build packages native libraries uncompressed. Keep Android Gradle
Plugin 8.5.1 or later and NDK r28 or later when updating the build; the
Flutter engine and any native dependencies must also support 16 KB pages.

The release bundle must be signed with the app's existing upload key. Create
the ignored `android\key.properties` file with the real values, keeping both
the passwords and keystore private and out of version control:

```properties
storePassword=<keystore-password>
keyPassword=<key-password>
keyAlias=<upload-key-alias>
storeFile=C:\\path\\to\\existing-upload-keystore.jks
```

Replace the placeholders; on Windows, backslashes in `storeFile` must be
doubled as shown. A missing signing configuration prevents the release bundle
from being built.

Before publishing, choose a version code higher than every code already
uploaded to Google Play, build a signed bundle, and verify that it requests
16 KB alignment. Replace `123` with the chosen code:

```powershell
flutter build appbundle --release --build-number 123
java -jar C:\path\to\bundletool-all.jar dump config --bundle=build\app\outputs\bundle\release\app-release.aab
```

The bundle configuration must contain `PAGE_ALIGNMENT_16K`. Also check the
`LOAD` and `GNU_RELRO` segments of every packaged native library, including
`arm64-v8a` and `x86_64`. A `GNU_RELRO` segment can end before a 16 KB
boundary if no writable data shares the protected page; follow the guide below
when interpreting it. Verify generated APK ZIP alignment with
`zipalign -c -P 16 4 <path-to-apk>` and test the app on a 16 KB device or
emulator (`adb shell getconf PAGE_SIZE` must print `16384`). See the
[Android 16 KB page size guide](https://developer.android.com/guide/practices/page-sizes)
for the complete verification steps. Previously uploaded bundles are not
changed; upload the newly signed bundle to Play and complete the normal release
process.
