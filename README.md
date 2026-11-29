# MODTUBE

A native SwiftUI video-app prototype with a dark Material You-inspired interface.

## Current status

- SwiftUI starter interface: home, search, library, settings
- Deployment target: iOS 15.0
- GitHub Actions builds an **iOS Simulator** app and uploads it as an artifact
- YouTube API key configuration is prepared, but search and playback integration are not connected yet

## Build

Open `MODTUBE.xcodeproj` in Xcode, or run the **MODTUBE iOS Build** workflow from the Actions tab.

The current workflow creates a simulator build only. It is not an installable iPhone IPA and is not signed for a physical device.

## Configure the YouTube API key

1. Open this repository on GitHub.
2. Go to **Settings → Secrets and variables → Actions**.
3. Under **Repository secrets**, choose **New repository secret**.
4. Set the name to `YOUTUBE_API_KEY`.
5. Paste the API key as the value and save it.
6. Run **Actions → MODTUBE iOS Build → Run workflow** (or push a commit to `main`).

The build workflow reads the key from `secrets.YOUTUBE_API_KEY` and passes it into the app's generated Info.plist. The source code does not contain the key. If the secret is not set, the app still builds with an empty key.

**Important security note:** GitHub Secrets prevents the key from being committed to this public repository, but an API key embedded in an iOS app can still be extracted from the compiled app. In Google Cloud, restrict the key to the **YouTube Data API v3** and the iOS app identifier `app.modtube.ios`. Do not use a privileged server credential or OAuth client secret as an app API key.

## YouTube integration limitations

The app does not bypass YouTube ads, access private streams, or automate unsupported comment uploads. Any future integration must use supported YouTube interfaces and respect account, API, and platform restrictions.

## Compatibility

The project targets iOS 15.0. Physical-device installation and signing will be configured separately.
