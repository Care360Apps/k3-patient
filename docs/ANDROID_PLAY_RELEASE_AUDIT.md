# Google Play Android release audit

29 November 2026 · Care360 Patient (`com.cnu.patient`) · main baseline `3f06a192`

## Source and artifact checks

- Source already pins compile and target API 36, min SDK 24 and AGP 8.11.1. Keep the app identity, backend contract, Flutter 3.38.4 pin and existing Gradle compatibility settings. The workflow enforces the committed dependency lock, compiles Android release with R8 configuration from this app, and inspects the packaged target SDK.
- The final AAB gate verifies every payload entry's JAR signature against the Play upload certificate, runs bundletool validation, audits the merged module manifests, checks ELF load segments in shipped ARM64/x86-64 libraries, and checks ZIP alignment on all generated APKs. This covers the actual native dependencies in the artifact, including SDK transitive libraries. The SHA-bound JSON report lists the resulting native libraries and permissions without including credentials, manifest values, or fingerprints.
- SDK findings: Agora 6.5.3 and MapLibre Flutter 0.27.1 are locked; neither proves binary compatibility by itself. An incompatible prebuilt library blocks artifact publication. Upgrade the affected SDK only after confirming its Android binary and exercising its current feature flows. Test on an API 36 device with `adb shell getconf PAGE_SIZE` returning `16384`, including release install/upgrade, edge-to-edge insets (including keyboards and navigation bars), denied permissions, video/audio and mapping where present. Repeat key scenarios on 4 KiB devices.
- Manifest findings: Source includes foreground precise/coarse location and legacy storage bounded to SDK 32/28. Check merged Agora camera/microphone and Bluetooth permissions, notifications, file picker and location disclosures. Review the report's actual merged permissions against in-app use, disclosures and Play permission forms. Exercise notifications, media selection, location, and camera/microphone permission and denial paths as applicable. Inspect notification payloads for health disclosures on lock screens.
- Account deletion: Settings uses the authenticated POST deletion route and the privacy screen links to https://medic.care360hms.com/privacy-policy. Verify backend support for the POST route and the live policy and external deletion request page. Verify the authorized test account's deletion on the deployed backend, including reauthentication or confirmation, applicable retained records, retention disclosures, token revocation and third-party deletion. The public deletion request URL and policy content require independent verification.

## Configure the protected build environment

Keep the existing upload-keystore and production secrets. Use the `play-internal-build` environment with required reviewers and branch restrictions. Supply these environment variables through GitHub Actions configuration.

| Variable | Trusted origin |
| --- | --- |
| `K3_PLAY_UPLOAD_SHA256` | This app's **upload key certificate** under Play Console App integrity. Copy the Console SHA-256. The Play app-signing certificate has a different purpose and may differ. |
| `K3_PLAY_LATEST_VERSION_CODE` | Highest used code across App Bundle Explorer and all tracks, including drafts and test tracks. Refresh immediately before every dispatch and recheck before upload. |
| `K3_PRODUCTION_FIREBASE_PROJECT_ID` | Approved production Firebase project that owns the Android app registration for this package. |
| `K3_STAGING_FIREBASE_PROJECT_ID` | Staging project ID when configured. |
| `K3_BUNDLETOOL_1_18_2_SHA256` | Trusted lowercase SHA-256 of Google's official [bundletool 1.18.2 JAR release asset](https://github.com/google/bundletool/releases/tag/1.18.2). |

Proposed dispatch version is **7.5.0+10**. Use it only after confirming availability and that it exceeds the highest code. The CI comparison uses the protected snapshot and cannot query Play for changes after that snapshot. Build from approved `main`; download the AAB and report after successful verification. No publishing step is configured.

## Console and deployment checks before submission

1. Verify package ownership and the upload-key pin in [App integrity](https://support.google.com/googleplay/android-developer/answer/9842756). Review App Bundle Explorer for versions and Play-generated APK/device compatibility after a manually authorized internal upload. Run staging and internal-track smoke tests with synthetic data.
2. Set the public, active, non-geofenced privacy policy URL in Play Console and verify in-app access. Reconcile the correct legal entity, purpose and collection/sharing disclosures, processors, retention and contact route with the production backend.
3. Enter a publicly accessible account-deletion request URL in Data safety where account-creation rules apply. Verify the page identifies this app and provides a working request route, data and retention details. Test both request paths independently.
4. Complete **Health apps** and **Data safety** declarations against the actual release and all relevant active versions. Review account and clinical fields, location, uploaded files and media, Agora, Firebase, push, mapping and payment SDKs where used. Determine what is collected/shared, purposes, optionality, transport protection, deletion and retention with the backend and privacy owners. Verify any health disclaimer or regulatory evidence required by the actual feature set.
5. Enter durable reviewer access under **App content**. Provide least-privilege synthetic Patient or verified-provider demo accounts and instructions for OTP, role/approval, regional settings and restricted features. Confirm the reviewer can complete core flows without receiving real patient records.

Official references: [API 36](https://support.google.com/googleplay/android-developer/answer/11926878), [16 KB pages](https://developer.android.com/guide/practices/page-sizes), [account deletion](https://support.google.com/googleplay/android-developer/answer/13327111), [health policy](https://support.google.com/googleplay/android-developer/answer/16679511), [App content and reviewer access](https://support.google.com/googleplay/android-developer/answer/9859455).
