#!/usr/bin/env python3
"""Source-only regression checks for release review; no credentials or API calls."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class PatientStoreSafetyContract(unittest.TestCase):
    def read(self, name):
        return (ROOT / name).read_text(encoding="utf-8")

    def test_release_bundle_keeps_existing_identity_and_targets_android_16(self):
        gradle = self.read("android/app/build.gradle")
        self.assertIn('applicationId "com.cnu.patient"', gradle)
        self.assertIn("compileSdk 36", gradle)
        self.assertIn("targetSdk 36", gradle)
        self.assertNotIn("K3_ANDROID_MAPS_API_KEY", gradle)

    def test_patient_does_not_request_background_location(self):
        manifest = self.read("android/app/src/main/AndroidManifest.xml")
        self.assertNotIn("ACCESS_BACKGROUND_LOCATION", manifest)
        self.assertIn('android:maxSdkVersion="32"', manifest)
        self.assertIn('android:maxSdkVersion="28"', manifest)
        self.assertNotIn("com.google.android.geo.API_KEY", manifest)

    def test_ios_permissions_are_contextual_and_native_tokens_not_logged(self):
        delegate = self.read("ios/Runner/AppDelegate.swift")
        self.assertNotIn("requestAuthorization(", delegate)
        self.assertNotIn("deviceToken.map", delegate)
        self.assertNotIn("print(\"APNs token", delegate)
        entry = self.read("lib/main.dart")
        sign_in = self.read("lib/Screen/Authentication/SignIn.dart")
        settings = self.read("lib/Screen/Screens/Setting.dart")
        self.assertNotIn("OneSignal.Notifications.requestPermission(true)", entry)
        self.assertNotIn("OneSignal.Notifications.requestPermission(true)", sign_in)
        self.assertIn("OneSignal.Notifications.requestPermission(true)", settings)
        self.assertIn("patient-enable-notifications", settings)

    def test_patient_maps_do_not_require_google_maps(self):
        for screen in (
            "Screens/MapView.dart",
            "Screens/HospitalsScreen.dart",
            "Screens/Laboratory.dart",
            "MedicineAndPharmacy/PharamacyDetail.dart",
            "Location/AddLocation.dart",
        ):
            with self.subTest(screen=screen):
                source = self.read(f"lib/Screen/{screen}")
                self.assertIn("MapLibreNearbyMap(", source)
                self.assertNotIn("GoogleMap(", source)
        self.assertNotIn("google_maps", self.read("pubspec.lock"))
        self.assertNotIn("GoogleMaps", self.read("ios/Podfile.lock"))
        self.assertNotIn(
            "K3_ANDROID_MAPS_API_KEY",
            self.read(".github/workflows/play-internal-aab.yml"),
        )

    def test_account_deletion_and_privacy_recovery_are_visible(self):
        settings = self.read("lib/Screen/Screens/Setting.dart")
        privacy = self.read("lib/Screen/Setting/PrivacyPolicy.dart")
        self.assertIn("showDeleteAccountDialog", settings)
        self.assertIn("PrivacyPolicy", settings)
        self.assertIn("loading = false;", privacy)
        self.assertIn("TextButton.icon(", privacy)
        self.assertIn("onPressed: loading ? null : appAllDetail", privacy)

    def test_account_deletion_uses_post_and_clears_session_before_signin(self):
        network = self.read("lib/api/network_api.dart")
        settings = self.read("lib/Screen/Screens/Setting.dart")
        prefs = self.read("lib/const/preference.dart")
        self.assertIn("@POST(Apis.deleteAccount)", network)
        self.assertNotIn("@GET(Apis.deleteAccount)", network)
        self.assertIn("await SharedPreferenceHelper.clearSecure()", settings)
        self.assertIn("await SharedPreferenceHelper.clearPref()", settings)
        self.assertIn("await auth.handleSignOut()", settings)
        self.assertIn("MaterialPageRoute<void>(builder: (_) => SignIn())", settings)
        self.assertNotIn("MaterialPageRoute(builder: (BuildContext context) => Home())", settings)
        self.assertIn("static Future<void> clearPref() async", prefs)

    def test_sensitive_checkout_and_auth_data_are_not_logged(self):
        checkout_paths = (
            "lib/Screen/Doctor/doctordetail.dart",
            "lib/Screen/Payment/StripePaymentScreenMedicine.dart",
            "lib/Screen/Payment/medicines_stripe_services.dart",
            "lib/Screen/Payment/StripePaymentScreen.dart",
            "lib/Screen/AppointmentRelatedScreen/appointment_stripe_service.dart",
            "lib/Screen/Payment/PaypalPaymentScreen.dart",
        )
        for path in checkout_paths:
            with self.subTest(path=path):
                source = self.read(path)
                self.assertNotRegex(source, r"print\(body\)")
                self.assertNotIn("Exception occur: $error stackTrace: $stacktrace", source)
                self.assertNotIn("Error is:---> $e", source)
                self.assertNotIn("exception:  $e", source)
        for path in ("lib/Screen/Authentication/SignIn.dart",
                     "lib/FirebaseProviders/auth_provider.dart"):
            with self.subTest(path=path):
                source = self.read(path)
                for raw in ("UserId ${user.uid}", "Firebase Auth UID after login",
                            "Firebase currentUser:", "Firebase custom token:",
                            "ensureFirebaseUser: currentUser"):
                    self.assertNotIn(raw, source)
        self.assertNotIn("print(dataMap?", self.read("lib/api/server_error.dart"))
        for path in ("lib/Screen/Authentication/SignIn.dart", "lib/main.dart"):
            self.assertIn("OneSignal.Debug.setLogLevel(OSLogLevel.none)",
                          self.read(path))

    def test_app_store_release_push_environment_is_production(self):
        proj = self.read("ios/Runner.xcodeproj/project.pbxproj")
        release = self.read("ios/Runner/RunnerRelease.entitlements")
        self.assertIn("CODE_SIGN_ENTITLEMENTS = Runner/RunnerRelease.entitlements", proj)
        self.assertIn("<string>production</string>", release)
        self.assertEqual(proj.count("PRODUCT_BUNDLE_IDENTIFIER = com.cnu.patient;"), 3)


if __name__ == "__main__":
    unittest.main()
