# Build the Android APK in GitHub Actions

This project now includes an Android export preset and a GitHub Actions workflow.

## Important
This workflow builds a **debug APK for testing**, not a Play Store release. It requires a GitHub account and a repository.

## Steps from an Android phone
1. Download and extract this ZIP.
2. In a browser, open https://github.com/new and create a repository named `cozy-moto-life`.
3. Upload the extracted project files and folders to the repository. Make sure `.github/workflows/android-apk.yml` and `export_presets.cfg` are included. GitHub's web upload may require uploading the files inside `.github` using the repository's Add file interface.
4. Open the repository's **Actions** tab.
5. Select **Build Cozy Moto Life Android APK** and tap **Run workflow** (or push to `main`).
6. Wait for the workflow to finish successfully.
7. Open the completed workflow run, scroll to **Artifacts**, and download `CozyMotoLife-Android-APK`.
8. Extract the artifact ZIP and install `CozyMotoLife-debug.apk`. Allow installation from that browser/file manager if Android asks.

## If the build fails
Open the failed workflow run and share the error log. Android SDK / Godot version compatibility may require adjusting the workflow.

## Prototype limitations
This build pipeline only packages the current prototype. It does not make the prototype a finished game. Multiplayer is experimental and requires network testing; internet multiplayer needs reachable server hosting/firewall configuration. Verify the APK on the target phone before sharing it.
