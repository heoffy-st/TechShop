# TechShop architecture

The app keeps the existing exam stack:

- `screens/` and `widgets/` contain Material 3 UI and navigation;
- `cubit/` owns reactive catalog and shop state;
- `repositories/` combine Retrofit/Dio API data with Firestore products;
- `services/` isolate Firebase Auth, Firestore, FCM and Firebase AI Logic;
- `models/` are serializable domain objects used by local persistence and Firestore snapshots;
- `lib/l10n/*.arb` are the source localization files; `strings.dart` remains a compatibility facade during the incremental UI migration;
- `SharedPreferences` stores non-sensitive local settings, cart, favorites, comparison and viewing history.

Firestore security is enforced server-side: user subcollections are owner-scoped, products and administrative order updates require the `admin` custom claim, and review writes are restricted to the authenticated review owner.
