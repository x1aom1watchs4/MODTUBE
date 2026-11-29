# MODTUBE

A native SwiftUI video-app prototype with a dark Material You-inspired interface.

## Current status

- SwiftUI starter interface: home, search, library, settings
- Deployment target: iOS 15.0
- GitHub Actions has a simulator build workflow and a separate signed-device IPA workflow
- YouTube API key configuration is prepared, but search and playback integration are not connected yet

## Simulator build

Open `MODTUBE.xcodeproj` in Xcode, or run **Actions → MODTUBE iOS Build**. This produces a simulator app, not an iPhone-installable IPA.

## Signed iPhone IPA

Run **Actions → MODTUBE Signed iPhone IPA** after configuring all signing secrets below. This workflow requires a valid Apple Development certificate exported as a password-protected .p12 file and an iOS Development provisioning profile for bundle ID `app.modtube.ios` that includes the target iPhone's UDID.

Create these repository secrets under **Settings → Secrets and variables → Actions**:

- `IOS_CERTIFICATE_BASE64`: base64 text of the exported Apple Development .p12 file
- `IOS_CERTIFICATE_PASSWORD`: password used when exporting that .p12 file
- `IOS_PROVISIONING_PROFILE_BASE64`: base64 text of the matching .mobileprovision file
- `APPLE_TEAM_ID`: Apple Developer Team ID
- `YOUTUBE_API_KEY`: YouTube Data API key (optional for building)

Do not upload certificate files, provisioning profiles, or passwords into the public repository or chat. The workflow stops with a clear error if a required signing secret is missing. Once it succeeds, download the **MODTUBE-iPhone-IPA** artifact from that Actions run.

A development-signed IPA is only installable on devices included in its provisioning profile and is subject to Apple's signing and profile expiration rules. Apple Developer enrollment/signing may require an adult account holder; ask a parent or guardian to manage the Apple developer account if you are under 18. Do not share Apple account passwords.

## YouTube API key

Add `YOUTUBE_API_KEY` as a repository secret. The workflow passes it into the app's generated Info.plist. GitHub Secrets keeps it out of the source repository, but a key embedded in an iOS app can still be extracted from the compiled app. In Google Cloud, restrict it to **YouTube Data API v3** and the iOS app identifier `app.modtube.ios`. Do not use a privileged server credential or OAuth client secret as an app API key.

## YouTube integration limitations

The app does not bypass YouTube ads, access private streams, or automate unsupported comment uploads. Any future integration must use supported YouTube interfaces and respect account, API, and platform restrictions.

## Compatibility

The project targets iOS 15.0 and is intended to support iPhone 7 and newer. Physical-device installation requires the signed IPA workflow above.
