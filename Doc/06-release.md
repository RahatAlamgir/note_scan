# Release guide (Google Play)

## 1. Permissions (audited)

The release app declares **one permission: `CAMERA`** (plus `uses-feature camera required=false`, so Play does not hide the app from devices without a camera). INTERNET and network state are removed.

- **Camera:** the in-app camera (`camera` plugin: live preview, page outline, manual shutter) asks for the permission with the system dialog the first time Scan opens. If it is denied, the screen shows a message with Retry; if it is blocked for good, the message says Settings > Apps > NoteScan > Permissions > Camera. Gallery import is always offered.

Deliberately NOT requested (Play reviews these closely):

- **Storage / photos (`READ_MEDIA_*`, `READ_EXTERNAL_STORAGE`)**: gallery images and PDFs are chosen with the system picker (`image_picker`, `file_picker`), and exports are written with the system "save file" dialog. No permission needed.
- **Internet / network state**: the app is fully offline. Libraries add these (and CAMERA), so `AndroidManifest.xml` removes them with `tools:node="remove"`. Check with `flutter build apk --release` and read `build/app/intermediates/merged_manifest/release/.../AndroidManifest.xml`.
- **Location, contacts, microphone, notifications**: not used.
- `android:allowBackup="false"` plus `backup_rules.xml` / `data_extraction_rules.xml`: documents are never copied to Google backups or to another phone automatically (matches "everything stays on your device").
- No camera feature is declared, so tablets and devices without a camera can install the app (gallery import works).

If you add a feature later (e.g. OCR, cloud sync), re-check this table and the Data safety form.

## 2. Before the first upload

1. **Application ID.** It is `com.notescan.app` (set in `android/app/build.gradle.kts`, also the `namespace` and the folder `kotlin/com/notescan/app`). It can never change after publishing. If you want another one (for example from your own domain), change it now in those three places.
2. **Upload key** (once, keep it safe and backed up; losing it is painful):
   ```powershell
   keytool -genkey -v -keystore C:\Users\YOU\keys\notescan-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Then copy `android/key.properties.example` to `android/key.properties` and fill it in. Without `key.properties` the release build is signed with the debug key and Play will reject it.
3. **Version.** `version: 1.0.0+1` in `pubspec.yaml` (`name+buildNumber`). The build number must increase with every upload.
4. **Build the bundle** (Play wants `.aab`, not `.apk`):
   ```powershell
   flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
   ```
   Keep the `build/symbols` folder for each release (it turns crash traces back into readable names; upload it in Play Console under the release's "Native debug symbols / deobfuscation" if asked).
   Output: `build\app\outputs\bundle\release\app-release.aab`. Enable Play App Signing when asked.
5. **Icon.** `scripts/make_icons.py` redraws the launcher icons (legacy + adaptive) and `store/play_store_icon_512.png` for the store listing.

## 3. Play Console answers

- **Data safety:** no data collected, no data shared. Camera images are processed on the device only and never leave it. Data is not encrypted in transit because nothing is transmitted. Users can delete all data by deleting documents or uninstalling.
- **Permissions declaration:** CAMERA only, used for scanning pages; images never leave the device.
- **Content rating:** no user content shared, no ads: Everyone.
- **Target audience:** 13+/general. Not designed for children.
- **Ads:** none. **App category:** Productivity (or Business).
- **Privacy policy URL:** Play requires one for apps that use the camera. Host a short page that says: the app works offline, scans and PDFs stay on the device, no accounts, no analytics, no ads, camera is used only for scanning, sharing happens only when you tap Share. (A suggested text is in `store/privacy-policy.md`.)
- **Target API:** 36 (current Flutter default; Play requires a recent level every year, so update Flutter before each yearly deadline).

## 4. Store listing texts

See `store/listing.md` (title, short and full description). Screenshots: take at least 2 phone screenshots (home, editor, document, export) from the emulator or a device.

## 5. Test before uploading

- Install the release build on a real phone: `flutter install --release` or `adb install -r build\app\outputs\flutter-apk\app-release.apk`.
- Scan with the camera (the system dialog asks for permission), deny it, then allow it; then switch it off in Settings and check the NoteScan message and gallery fallback; save, export PDF, share, view.
- Create a Play Console internal test track first and install from there.

## 6. App size

- The `.aab` file on disk is about 69 MB because it holds the code for every phone type (arm64, arm32, x86_64). **Users do not download that**: Google Play sends only the part for their phone, about **28 MB** (measured: arm64 APK 27.9 MB, arm32 23.9 MB).
- Biggest parts (arm64): Flutter engine 11 MB, app code 9 MB, PDF engine (pdfium, needed for PDF import and the viewer) 6.6 MB, SQLite 1.7 MB, font 0.5 MB. Images are not bundled.
- To test the real size on your own phone: `flutter build apk --release --split-per-abi` and install `app-arm64-v8a-release.apk`.
- Do not hand out the single big `app-release.apk` (82 MB, all phone types) as the final file.
