# HomeChef Hub

HomeChef Hub is a Flutter app for browsing home-cooked meals and tracking orders. Customers can see who prepared a meal, check the price per plate and order it while it’s available. The **My Orders** screen follows each order from **Placed** to **Cooking** to **Ready**.

Built by [Mahiman Bhatt](https://github.com/bhattmahiman) for the **Firebase Integration & Device Features** module at TOPS Technologies.

## What you can do

- Manage chef records and browse meals by chef, city, price and availability.
- Sign in with Firebase Authentication and edit your name, city and profile photo.
- Take a photo or choose one from the gallery. The app requests camera permission only when you choose Camera.
- See your saved name and avatar update in the meal list header. If you have no photo, the header uses your first initial.
- Place an order from a meal card. Sold-out meals have a disabled button.
- Open **My Orders** to see your orders, newest first, with live status updates.

## Run on Android

You’ll need Flutter with Dart, Android Studio with an Android SDK, an emulator or Android phone, and access to a Firebase project. Install the Firebase CLI and FlutterFire CLI before configuring the app.

### 1. Get the project

```bash
git clone https://github.com/bhattmahiman/homechef_hub.git
cd homechef_hub
flutter doctor
flutter pub get
```

### 2. Connect Firebase

1. Open the [Firebase console](https://console.firebase.google.com/) and create or select a development project.
2. Under **Authentication → Sign-in method**, enable **Email/Password**.
3. Create a Cloud Firestore database. Configure access for the test accounts you plan to use.
4. From the project root, run the following commands and select your Firebase project when prompted.

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android
```

The Android application ID used during development was `com.example.homechef_hub`. If you changed it, use the ID from `android/app/build.gradle.kts` when checking your Firebase registration.

### 3. Start the app

```bash
flutter devices
flutter analyze
flutter run
```

If several devices are connected, use `flutter run -d DEVICE_ID` with an ID from `flutter devices`. To test the gallery on an emulator, first drag a sample image onto the emulator.

## Try the order flow

1. Sign in and open the meal list. If the database is empty, add a chef and an available meal, such as **Gujarati Thali** at **₹150** per plate.
2. Tap **Order**, then open **My Orders** from the menu.
3. Open **Firestore Database → orders** in the Firebase console. Find the document matching the meal title and customer UID.
4. Change the document’s `status` field to `cooking`, then to `ready`. Keep the order screen open to see each update.

| Firestore value | Chip colour | Meaning |
| --- | --- | --- |
| `placed` | Blue | The order has been recorded |
| `cooking` | Orange | The meal is being prepared |
| `ready` | Green | The meal is ready |

The capstone demo uses the Firebase console to advance order status. Each order records one meal and its price at the time of ordering.

## How the app works

| Component | Responsibility |
| --- | --- |
| Flutter and Dart | Screens, navigation and Material widgets |
| Firebase Authentication | Account sign-in and user identity |
| Provider and `SessionProvider` | Share the active user across screens |
| Cloud Firestore | Store profiles, meals and orders and stream changes |
| `image_picker` and `permission_handler` | Select photos and handle camera access |

### Profiles and photos

The profile screen saves a photo in `users/{uid}.photoBase64`. The picker uses a maximum width of 300 pixels and image quality 60. The app checks the selected image **before Base64 encoding** and rejects anything larger than 100,000 bytes. The 90-pixel avatar previews the selection before saving.

`UserAvatarHeader` listens to the signed-in user’s document. A missing document falls back to **User**, so the meal list still opens while a profile is being set up.

### Firestore data

| Document | Main fields |
| --- | --- |
| `users/{uid}` | `name`, `email`, `city`, `role`, `photoBase64`, `createdAt` |
| `meals/{mealId}` | `title`, `chefName`, `city`, `pricePerPlate`, `isAvailable`, `photoBase64` |
| `orders/{orderId}` | `mealId`, `mealTitle`, `pricePerPlate`, `customerUid`, `status`, `placedAt` |

The order stores the meal document ID and copies the title and price so later menu edits leave the original order details intact. New orders start with `status` set to `placed` and `placedAt` set to `Timestamp.now()`.

### Customer order history

The `/my-orders` route gets the UID from `SessionProvider` and listens to a filtered query.

```dart
FirebaseFirestore.instance
    .collection('orders')
    .where('customerUid', isEqualTo: uid)
    .snapshots();
```

On each snapshot, the screen sorts the results by `placedAt` in descending order in Dart. The query deliberately omits `orderBy()` to meet the capstone requirement.

For a deployment beyond the classroom demo, enforce ownership in Firestore rules, restrict status changes to authorised staff and validate meal prices and availability before accepting orders. The example query only controls which records the screen requests.

## Key source files

| File | Purpose |
| --- | --- |
| `lib/main.dart` | Firebase initialisation, providers and named routes |
| `lib/models/chef.dart` | Chef data model |
| `lib/screens/chef_list_screen.dart` | Chef directory |
| `lib/screens/add_chef_screen.dart` | Chef entry form |
| `lib/providers/session_provider.dart` | Current authentication session |
| `lib/screens/profile_screen.dart` | Profile editing and photo storage |
| `lib/widgets/photo_picker_buttons.dart` | Reusable camera and gallery controls |
| `lib/widgets/user_avatar_header.dart` | Live profile header |
| `lib/screens/meal_list_screen.dart` | Meal availability and order placement |
| `lib/screens/my_orders_screen.dart` | Customer order history and status chips |

## Manual verification

| Check | Expected result |
| --- | --- |
| Deny camera permission, then open Gallery | The app remains usable and the gallery opens |
| Select a photo over 100,000 bytes | A message appears and the previous photo remains |
| Save a photo and restart the app | The saved avatar reappears |
| Edit the profile name in Firestore | The meal list header updates without a refresh |
| Mark a meal sold out | Its Order button becomes disabled |
| Place three orders | Three documents appear and the newest order is listed first |
| Change an order from placed to cooking to ready | The chip updates from blue to orange to green |
| Sign in with a new account | The first account’s orders disappear |

## Troubleshooting

- **Binding has not yet been initialized** — Call `WidgetsFlutterBinding.ensureInitialized()` before awaiting `Firebase.initializeApp()` in `main()`.
- **Android SDK mismatch** — If `permission_handler_android` requests API 37, install Android SDK Platform 37 and check that the Android Gradle Plugin supports the selected compile SDK.
- **Permission denied in Firestore** — Check the selected Firebase project, signed-in UID and deployed rules for the affected collection.
- **Orders are missing** — Compare the saved `customerUid` with the active account’s UID and check that `placedAt` is a Firestore timestamp.

## Project background

HomeChef Hub grew from a local chef directory into a Firebase-backed Flutter application across seven practice sessions and two capstone sessions. The final capstone brings together profile photos, live user data, meal ordering and customer-specific order history.

[GitHub repository](https://github.com/bhattmahiman/homechef_hub) · [Developer portfolio](https://mahiman-portfolio.vercel.app/)
