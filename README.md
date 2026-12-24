# Swift iOS starter

This repository was created with RepoBox. It has a small SwiftUI app and a GitHub Actions workflow that builds an unsigned arm64 IPA and publishes it as a release tagged `ipa-<run_number>` with the file `StarterApp-unsigned.ipa`.

## Get an installable IPA

1. Open the **Actions** tab and wait for **Build unsigned IPA** to finish (it starts on the first push to `main`).
2. Open **Releases** and download `StarterApp-unsigned.ipa` from `ipa-1`.
3. Sign the IPA with your own certificate and provisioning profile, then install it on your iPhone.

You can also start a build by hand: **Actions > Build unsigned IPA > Run workflow**.

## Change the app

- App code: `StarterApp/StarterApp/App.swift`
- Bundle ID: `com.example.starterapp` in `StarterApp/StarterApp.xcodeproj/project.pbxproj` (change it to the bundle ID of your provisioning profile before you sign).
- Display name: `StarterApp/StarterApp/Info.plist`

## Token scopes (if you push from RepoBox)

RepoBox needs a classic token with the `repo` and `workflow` scopes to create this repository and commit the workflow file.