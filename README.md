# Merchant Orders

A Flutter app for merchants to follow the shipping progress of their customer orders: dashboard statistics, orders by status, Excel export, remarks, order tracking on a map, and push notifications when an order's status changes.

Built for the Parallax Technologies Mobile App Developer selection test. Design reference: [Figma file](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=0%3A1&t=wgN1m4Qj1rNI65tR-1).

## Screenshots

<table>
  <tr>
    <td align="center"><img src="assets/screenshots/splash.png" width="180" alt="Splash screen"><br><sub>Splash</sub></td>
    <td align="center"><img src="assets/screenshots/login.png" width="180" alt="Login screen"><br><sub>Login</sub></td>
    <td align="center"><img src="assets/screenshots/forgotPassword.png" width="180" alt="Forgot password"><br><sub>Forgot password</sub></td>
    <td align="center"><img src="assets/screenshots/sideMenu.png" width="180" alt="Side menu"><br><sub>Side menu</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/screenshots/dashboard.png" width="180" alt="Dashboard screen"><br><sub>Dashboard</sub></td>
    <td align="center"><img src="assets/screenshots/statusStatisticks.png" width="180" alt="Status statistics screen"><br><sub>Status statistics</sub></td>
    <td align="center"><img src="assets/screenshots/orders.png" width="180" alt="Orders screen"><br><sub>My orders</sub></td>
    <td align="center"><img src="assets/screenshots/allOrders.png" width="180" alt="All orders screen"><br><sub>All orders</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/screenshots/orderDetails.png" width="180" alt="Order details"><br><sub>Order details</sub></td>
    <td align="center"><img src="assets/screenshots/orderHistory.png" width="180" alt="Order history"><br><sub>Order history</sub></td>
    <td align="center"><img src="assets/screenshots/invoiceHistory.png" width="180" alt="Invoice history"><br><sub>Invoice history</sub></td>
    <td align="center"><img src="assets/screenshots/remarks.png" width="180" alt="Remarks"><br><sub>Remarks</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/screenshots/trackOrder.png" width="180" alt="Track order"><br><sub>Track order</sub></td>
  </tr>
</table>

## What is covered and what is not

### Covered

| Requirement                                     | How it works                                                                                                                                                                                                 |
| ----------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Loading page with logo                          | Splash screen plays the animated logo for one full loop, while the app checks for a saved session.                                                                                                           |
| Login (email and password)                      | Calls the Postman mock server. "Remember me" keeps the session in secure storage.                                                                                                                            |
| Dashboard: order, finance and status statistics | Loaded from the mock server, with pull-to-refresh, error and retry states. Status Statistics has expandable tiles and "see more".                                                                            |
| Orders by status                                | A card per status with live counts, and a list for each status. Counts and lists update live from Firestore.                                                                                                 |
| Download orders as Excel                        | Builds an `.xlsx` of the orders in the current list, stores a copy in Firestore (`exports` collection), and opens the share sheet to save or send it.                                                        |
| View and add remarks                            | The "General Remark" tab shows remarks and has a box to add one. Remarks are saved in Firestore.                                                                                                             |
| Order details                                   | Popup with order, merchant and customer details, plus Order History, Invoice History and Remarks tabs.                                                                                                       |
| Order location tracking                         | Map with pickup and destination markers, the road route, and a rider marker placed along the route according to the order's status. It moves when the status changes.                                        |
| Push notifications on status change             | A small Node API (called from Postman) updates the order and sends a Firebase Cloud Messaging push. The app shows a styled banner when open, and Android shows a system notification when in the background. |
| Design pattern and state management             | Feature-first folders with BLoC / Cubit, and a clear split between UI, state and data.                                                                                                                       |
| Error handling                                  | Friendly messages for no connection, timeouts, bad credentials and server errors; retry buttons; the app never crashes on a failed push or Excel upload.                                                     |
| Unit tests                                      | Auth, dashboard and orders BLoCs, the Excel builder, formatters and route maths.                                                                                                                             |

### Not covered, or simplified

- **iOS push notifications** are not set up (they need a paid Apple developer account). The app was built and tested on **Android**.
- **The bell icon** only shows a "No new notifications" message. There is no notification list yet.
- **Tapping a system notification** (app in the background) opens the app but does not open the order.
- **Forgot password** has the UI from the design, but is not connected to a backend.
- **Rider position is estimated** from the order status. It is not live GPS.
- **Remark tags** are displayed ("No Specified Tags") but cannot be added.
- **Dashboard numbers come from the mock server** and are not calculated from the orders in Firestore, so they don't match the order counts.
- **Icons:** the Figma illustrated icons were replaced with Material icons.
- **Push targeting:** every logged-in device subscribes to one topic (`orders`). A real system would target per merchant.
- **Security:** the Firestore rules are open for the demo, and login is a mock.
- No widget or integration tests, and no pagination on the order list.

## Tech stack

| Area               | Choice                                                           |
| ------------------ | ---------------------------------------------------------------- |
| Framework          | Flutter 3.50, Material 3 through the `material_ui` package       |
| State management   | `flutter_bloc` (BLoC and Cubit)                                  |
| Navigation         | `go_router`                                                      |
| HTTP               | `dio`                                                            |
| Backend simulation | Postman Mock Server (login and dashboard)                        |
| Database           | Cloud Firestore (orders, remarks, Excel copies)                  |
| Push               | Firebase Cloud Messaging, with a small Node.js API to trigger it |
| Excel              | `excel` package, shared with `share_plus`                        |
| Map                | `flutter_map` with OpenStreetMap tiles, road routes from OSRM    |
| Secure storage     | `flutter_secure_storage`                                         |
| Tests              | `flutter_test`, `bloc_test`, `mocktail`                          |

## Project structure

```
lib/
  main.dart            Firebase setup and app start
  app.dart             Dependency wiring and routes
  core/                Theme, network client, push notifications, shared widgets, formatters
  features/
    auth/              Splash, login, session (data / bloc / presentation)
    dashboard/         Dashboard and status statistics
    orders/            Orders grid, lists, details popup, remarks, Excel export
    tracking/          Map, route service, status-to-progress logic
backend/               Node API that updates a status and sends the push
postman/               Postman collection for the mock server and the status API
test/                  Unit tests
```

Each feature keeps its data (models, repositories), its BLoCs, and its screens separate. Screens never call the network or Firestore directly. They send events to a BLoC, which talks to a repository. Repositories are abstract where it helps (`OrdersRepository`, `ExportStore`), so Firestore can be swapped for a fake in tests.

## Getting started

### Prerequisites

- Flutter 3.50 or newer, and an Android emulator or phone **with Google Play services** (needed for push)
- Node.js 18 or newer (for the push API)
- A free [Firebase](https://console.firebase.google.com) account and a free [Postman](https://www.postman.com) account

### 1. Install dependencies

```bash
git clone https://github.com/FaiqueMZM/merchant_orders
cd merchant_orders
flutter pub get
```

### 2. Set up Firebase

The app needs its own Firebase project (free Spark plan is enough).

1. Create a project in the Firebase console.
2. Create a **Firestore Database** (any region).
3. In **Firestore → Rules**, publish these rules so the demo can read and write (the default "test mode" rules expire after 30 days):

   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /orders/{doc} { allow read, write: if true; }
       match /exports/{doc} { allow read, write: if true; }
     }
   }
   ```

4. Connect the app to your project:

   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure --project=<your-project-id> --platforms=android --yes
   ```

   This replaces `lib/firebase_options.dart` and `android/app/google-services.json`.

On the first run the app fills an empty database with 24 demo orders by itself.

### 3. Set up the mock server (login and dashboard)

1. In Postman, **Import** `postman/merchant-orders.postman_collection.json`.
2. Create a **Mock Server** from the collection `Merchant Orders API`. Untick "Make mock server private" and copy the URL.
3. Point the app at it, either by running with:

   ```bash
   flutter run --dart-define=API_BASE_URL=<your-mock-server-url>
   ```

   or by changing the default in `lib/core/network/api_client.dart`.

The mock returns a token for any login. To see the error response, call login with the header `x-mock-response-code: 401`.

| Endpoint                 | Purpose                              |
| ------------------------ | ------------------------------------ |
| `POST /auth/login`       | Returns a token and the merchant     |
| `GET /dashboard/summary` | Order, finance and status statistics |

### 4. Run the app

```bash
flutter run
```

Log in with `demo@merchant.lk` / `password123` (any valid-looking email and a password of 6+ characters also works). Allow notifications when asked.

### 5. Run the push API (status updates and notifications)

1. In the Firebase console, open **Project settings → Service accounts → Generate new private key**.
2. Save the file as `backend/serviceAccountKey.json`. **It is ignored by git. Never commit it.**
3. Start the API:

   ```bash
   cd backend
   npm install
   npm start
   ```

4. Change an order's status from the Postman collection (**Local order status API → Update order status**), or with curl:

   ```bash
   curl -X PATCH http://localhost:3000/orders/CFC0060302/status \
     -H "Content-Type: application/json" \
     -d '{"status":"delivered"}'
   ```

   Allowed statuses: `draft`, `confirmed`, `pickup_rider_assigned`, `picked_up`, `delivered`, `partially_delivered`, `rescheduled`, `failed_to_deliver`, `cancelled`.

The order updates in Firestore, so every screen showing it changes live. Every logged-in device also gets a push notification.

### Quick demo

1. Log in, then open **My Orders → Confirmed → ⋮ → Track order** to see the map.
2. Leave that screen open, then send `{"status":"picked_up"}` and then `{"status":"delivered"}` for that order. The banner appears and the rider moves along the route.
3. Press Home on the device and send another status to see the system notification.
4. In any order list, tap the download icon to export the list as Excel.

## Tests

```bash
flutter test
flutter analyze
```

The tests cover login and session handling, the dashboard and orders BLoCs, the Excel builder, the formatters, and the route calculations. They use mocks, so they need no network or Firebase.

## Implementation approach and decisions

- **BLoC per feature.** Events in, states out, so screens have no logic and are easy to follow. Each BLoC depends on a repository interface.
- **Firestore for orders.** It gives live updates for free: when a status changes, the lists, counts, order popup and map all update. It also stores remarks and the Excel copies, as the brief suggested.
- **A Node API for push, not Cloud Functions.** Cloud Functions need a paid Firebase plan. A small Express app with the Firebase Admin SDK does the same job on the free plan, and it is the "specific API to update order status using Postman" that the brief mentions.
- **OpenStreetMap instead of Google Maps.** The brief allows "a location API service like Google Maps". Google Maps needs a billing account and a private API key, which would stop anyone else from running the app. `flutter_map` with OSRM needs neither. If OSRM is unreachable, the map falls back to a straight line and says the route is approximate.
- **Mock data stays out of the UI.** Everything the screens show goes through a repository, so replacing the mock server with a real API only changes the data layer.
- **Typos in the design were fixed** ("Frogot password?" and "Powerd by").

## Challenges

- **Flutter 3.50 moved Material into a separate `material_ui` package,** so all UI imports use it instead of `flutter/material.dart`.
- **Firebase on newer Android needed a manifest setting** (`firebase_messaging_installation_id_enabled`) before topic subscriptions worked.
- **The emulator's Google Play services** were too old to receive push until they were updated, so a recent emulator image or a real phone is best for the push demo.
- **The splash animation was cut off on a cold start,** because the timer started before the first frame. The splash now measures the GIF and waits for one full loop.
- **Name clash:** `cloud_firestore` has its own `Order` class, so Firestore imports use `hide Order`.