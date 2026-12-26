# Releasing a version

## Before the first Android release: make the signing key
**The owner does this, once.** Android uses the key to know that an update comes from the same maker. If it is lost, no update can ever be installed over the app, and the café would have to move its records by backup.

1. Open a terminal in a folder that is **not** in this repository, and run this. It asks for a password and a few names.

   ```powershell
   & "$env:JAVA_HOME\bin\keytool" -genkeypair -v -keystore cafe-nahum.jks -alias cafe -keyalg RSA -keysize 4096 -validity 10000
   ```

   If `JAVA_HOME` is not set, `flutter doctor -v` shows where Java is.
2. Copy `cafe-nahum.jks` to two places that are not this computer, such as two USB drives. Write the password on paper and keep it with the recovery code.
3. Make the file `apps/pos/android/key.properties`:

   ```properties
   storeFile=C:/path/to/cafe-nahum.jks
   storePassword=the password
   keyAlias=cafe
   keyPassword=the password
   ```

This repository is public. `key.properties`, `*.jks` and `*.keystore` are ignored by git; keep it that way, and never send the password to anyone or paste it into a chat.

## Every release
1. Raise `version` in `apps/pos/pubspec.yaml` (both parts, such as `1.1.0+2`) and `lib/version.dart`. A test checks that they match.
2. If the database changed, add a sample of the old version: see `tool/fill_old_versions.py`.
3. Run all the checks, and wait for GitHub to pass.
   Then run a whole day on a real device: setup, a sale, a restart, closing, a backup, and restoring it. It uses a folder of its own and leaves the café's records alone.

   ```powershell
   cd apps/pos; flutter test integration_test -d windows
   ```

   For Android, plug the device in and use its name from `flutter devices` instead of `windows`. Use a spare device: installing a test build over the café's app is refused, and removing the app to make room deletes its records.
4. **Android:**

   ```powershell
   cd apps/pos; flutter build apk --release
   ```

   The file is `build/app/outputs/flutter-apk/app-release.apk`. Without the key the build is unsigned and Android refuses to install it. That is on purpose.
5. **Windows:** on GitHub, open Actions → **Windows installer** → Run workflow, or push a tag such as `v1.1.0`. It builds the installer, installs it, updates it, removes it, checks that the records survive, and keeps the file under Artifacts.
6. **Browser (iPad):** every push to `main` that passes the checks is published at <https://zneb21.github.io/cafe_pos/>. To try the same build on this computer first:

   ```powershell
   dart tool/build_web.dart
   ```

   `apps/pos/web/sqlite3.wasm` has to match the `sqlite3` package. When that package is updated, take the file from the [same release](https://github.com/simolus3/sqlite3.dart/releases), and run the browser tests (`apps/pos/test/browser_test.dart` says how).
7. Install over the old version on a device with real records, after saving a backup.

Windows shows a "Windows protected your PC" warning, because the installer has no paid certificate. Choose **More info → Run anyway**.

## Never change
- The web address, and the names in `lib/data/device/browser_store.dart`. A browser keeps records by address, so a new one opens an empty app.
- The Android `applicationId`, the Windows `CompanyName` and `ProductName`, and the installer's `AppId`. Each one is how an update finds the records already on the device.

## Not checked yet
iPhone, iPad and Mac builds need a Mac. The project files are there, but nobody has built them. The browser version has been checked in Edge and Chrome, not yet in Safari on an iPad.
