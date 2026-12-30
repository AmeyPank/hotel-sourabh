# Hotel Sourabh — Nanded

Responsive **Flutter Web & Android** hospitality app for **Hotel Sourabh** (*Bar • Restaurant • Banquet • Lodging*), Malegaon Road, Taroda Kh., Near Jain Mandir, Ashtvinayak Nagar, Nanded, Maharashtra 431605.

**Live Web App:** https://ameypank.github.io/hotel-sourabh/

## Features
- **Adaptive Responsive UI:** Bottom `NavigationBar` on mobile and side `NavigationRail` on tablet/desktop web.
- **Home:** Hero showcase, Open 24 Hours & rating badges, one-tap Call / WhatsApp / Directions / Banquet actions, core offerings, amenities, and nearby Nanded landmarks.
- **Rooms & Lodging:** Deluxe, Executive, Superior, and Family/Add-on rooms with live stay estimator (dates, rooms, guests, Room Only / MAP) and WhatsApp/local request saving.
- **Restaurant & Bar:** Segmented menu viewer, search, Veg filter, sticky order bag, Dine-In / Room Service / Takeaway summary, and Table Reservation sheet. *(Sample menu prices are indicative — confirm current specials with hotel staff.)*
- **Banquet & Events:** Banquet Hall & Garden Lawn showcase with event enquiry form.
- **Info & Contact:** Address copy, Google Maps directions, direct Call/WhatsApp links, guest policies (`12:00 PM` check-in / `11:00 AM` check-out), and persistent **My Requests** history.

## Scalable Architecture
```
lib/
├── core/
│   ├── constants.dart        # Verified Hotel Sourabh contact & business metadata
│   └── theme.dart            # Material 3 warm hospitality design tokens
├── data/
│   └── hotel_repository.dart # Single source of truth (swap for API/Firestore later)
├── models/
│   └── models.dart           # Typed domain models
├── services/
│   ├── launcher_service.dart # Call, WhatsApp, Maps, Clipboard
│   └── storage_service.dart  # Cross-platform local persistence (SharedPreferences)
├── state/
│   └── app_state.dart        # Navigation, cart & saved-requests state
├── widgets/
│   └── shared_widgets.dart   # Reusable responsive UI building blocks
├── screens/                  # Home, Rooms, Dining, Events, Info
└── main.dart                 # Responsive app shell
```

## Run Locally
```bash
flutter pub get
flutter run -d chrome     # Web
flutter run               # Connected Android device
```

## Rebuild & Deploy
```bash
flutter build web --release --base-href "/hotel-sourabh/"
flutter build apk --release
```
