# Admin, payment and TechAI setup

## Admin role

The app checks the Firebase Authentication custom claim `admin` and Firestore rules check the same claim server-side. Set it only from a trusted local Firebase Admin script or Cloud Function; never from the client. After changing a claim, sign out/in to refresh the ID token.

## Demo payment

The static page in `hosting/payment/index.html` is intentionally a test page. Deploy it with `firebase deploy --only hosting`, then open `/payment/?order=ORDER_ID&amount=249990&return=techshop://payment`. It does not collect card data and does not represent a real bank payment.

## TechAI

Before enabling Gemini, create a Firebase project, enable Firebase AI Logic/Gemini Developer API on the no-billing free quota, configure App Check, and add the project configuration with FlutterFire. Do not put a Gemini API key in Dart or commit it. The app should use the Firebase AI Logic client and a server-side rate limit; if the quota is unavailable, keep the FAQ fallback enabled.

## Android debug App Check token

The debug build uses `AndroidProvider.debug`. Run the app on the test device, then read Logcat/PowerShell output for `Enter this debug secret into the allow list`. Copy that token only temporarily. In Firebase Console open **Security > App Check > Apps**, find **TechShopAndroid**, open the overflow menu, choose **Manage debug tokens**, register the token, and then restart the app. Never put the token in Dart, Gradle, `.env`, or Git. For release builds replace the debug provider with Play Integrity after registering the production app.
