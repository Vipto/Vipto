# Vipto

> Hyperlocal Product Discovery Platform

Vipto is a Flutter-based hyperlocal marketplace that connects nearby buyers with local stores.

The repository contains **two independent Flutter applications**:

```
Root
│
├── vipto/           → Buyer Application
│
└── vipto_seller/    → Seller Application
```

---

# Applications

## 📱 Buyer App (`vipto`)

Features:

- Browse nearby products
- View product details
- Search products
- Send availability requests
- View request status
- Profile management

---

## 🏪 Seller App (`vipto_seller`)

Features:

- Seller Login
- Store Setup
- Upload Products
- Manage Products
- Receive Buyer Requests
- Accept / Reject Requests
- Seller Profile

---

# Prerequisites

Before running the project, make sure the following are installed.

### Flutter SDK

https://flutter.dev/docs/get-started/install

Verify installation

```bash
flutter doctor
```

Resolve all issues shown by Flutter Doctor before continuing.

---

### Android Studio

Install Android Studio

https://developer.android.com/studio

Required:

- Android SDK
- Android SDK Platform
- Android Emulator (optional)

---

### VS Code (Recommended)

Install:

https://code.visualstudio.com

Extensions:

- Flutter
- Dart

---

### Git

Install Git

https://git-scm.com

Verify

```bash
git --version
```

---

# Clone Repository

```bash
git clone <repository-url>
```

Example

```bash
git clone https://github.com/USERNAME/vipto.git
```

Move inside repository

```bash
cd vipto
```

---

# Repository Structure

```
vipto
│
├── vipto
│
└── vipto_seller
```

Each folder is an independent Flutter application.

---

# Running Buyer App

Move into Buyer project

```bash
cd vipto
```

Install packages

```bash
flutter pub get
```

Check Flutter

```bash
flutter doctor
```

Run application

```bash
flutter run
```

---

# Running Seller App

Return to repository root

```bash
cd ..
```

Move into Seller project

```bash
cd vipto_seller
```

Install packages

```bash
flutter pub get
```

Run application

```bash
flutter run
```

---

# Firebase Configuration

Both applications require Firebase.

Each application contains:

```
android/app/google-services.json
```

Firebase services used:

- Firebase Core
- Cloud Firestore
- Firebase Storage
- Firebase Authentication

If Firebase configuration is changed, download a new

```
google-services.json
```

from Firebase Console and replace the existing file.

---

# Flutter Packages

Main packages used:

```
firebase_core
cloud_firestore
firebase_auth
firebase_storage
google_maps_flutter
geolocator
geocoding
permission_handler
cached_network_image
image_picker
shared_preferences
url_launcher
http
```

Install dependencies

```bash
flutter pub get
```

---

# Cleaning Project

If build errors occur

```bash
flutter clean
```

Then

```bash
flutter pub get
```

Run again

```bash
flutter run
```

---

# Useful Flutter Commands

Get Packages

```bash
flutter pub get
```

Upgrade Packages

```bash
flutter pub upgrade
```

Clean Project

```bash
flutter clean
```

Run Project

```bash
flutter run
```

Run on Specific Device

```bash
flutter run -d <device-id>
```

Check Connected Devices

```bash
flutter devices
```

Analyze Project

```bash
flutter analyze
```

Build APK

```bash
flutter build apk
```

Build App Bundle

```bash
flutter build appbundle
```

---

# Switching Between Applications

Buyer

```bash
cd vipto
flutter run
```

Seller

```bash
cd ..
cd vipto_seller
flutter run
```

---

# Common Errors

## Packages Not Found

Run

```bash
flutter pub get
```

---

## Gradle Error

Run

```bash
flutter clean
flutter pub get
flutter run
```

---

## Device Not Found

Check

```bash
flutter devices
```

Enable USB Debugging on Android phone.

---

## Firebase Error

Verify:

- google-services.json exists
- Firebase project is correct
- SHA keys are added (if required)

---

## Location Permission

Grant location permission when prompted.

Without location permission, nearby product discovery may not work correctly.

---

# Development Workflow

After pulling latest code

```bash
git pull
```

Move into application

```bash
cd vipto
```

or

```bash
cd vipto_seller
```

Install packages

```bash
flutter pub get
```

Run application

```bash
flutter run
```

---

# Technology Stack

Frontend

- Flutter

Backend

- Firebase

Database

- Cloud Firestore

Authentication

- Firebase Authentication

Storage

- Firebase Storage

Maps

- Google Maps

Location

- Geolocator

---

# Project Status

Current Version

MVP (Minimum Viable Product)

Implemented:

- Buyer Application
- Seller Application
- Firestore Integration
- Product Upload
- Product Discovery
- Availability Request System
- Profile
- Maps Integration

Future Improvements

- Push Notifications
- OTP Authentication
- Product Editing
- Inventory Management
- Analytics Dashboard
- Chat System
- Online Payments

---

# Contributors

Students working on this repository should carefully read:

- LICENSE.md
- CONTRIBUTOR_AGREEMENT.md
- TERMS_OF_SERVICE.md
- PRIVACY_POLICY.md

before making any contributions.

---

**Ownership of Contributions.** Any source code, software, technical solution, design, documentation, feature, product idea, or other work created, developed, modified, or contributed by any intern, contributor, volunteer, or other individual specifically for or in connection with Vipto shall be the exclusive property of Vipto. The individual making the contribution shall not acquire any ownership, copyright, intellectual property, or other proprietary rights in such contribution solely by creating or contributing it. All such rights shall belong exclusively to Vipto, subject to any rights in pre-existing intellectual property that was independently created before the individual's engagement with Vipto.


# Owner

**Ayush Vaidya**

Project: **Vipto**

All intellectual property rights remain with the project owner as described in the repository documentation.
