<div align="center">

<br>

<img src="assets/logo.png" width="140" style="border-radius: 28px; box-shadow: 0 8px 16px rgba(0,0,0,0.15);"/>

# Parchment / Folio

**Premium Notes & Tasks Manager for Android & iOS**

Organize your life with tactile, offline-first notes and categories. Designed with high-end dark/light modes and geometric typography.

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=flat-square&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=flat-square)

<br>

</div>

---

## ✨ Overview

**Parchment / Folio** is a premium, production-ready utility application designed for high-performance productivity. Manage your tasks and thoughts seamlessly with fully persistent local storage, interactive gesture-based swiper card notes, time-aware personalized greetings, and a beautiful custom theme engine that adapts automatically to system dark/light modes.

---

## 🎨 Design & Aesthetic System

Our design prioritizes absolute visual excellence, smooth responsiveness, and micro-animations to wow users:

- **Typography**: Complete migration to the modern, geometric **Outfit** font family from Google Fonts.
- **Dark Mode**: Rooted in grounding espresso/charcoal tones (`#12120F`) and glowing lime-sand accents (`#D4E157`).
- **Light Mode**: Re-imagined as tactile parchment paper cream (`#F9F8F3`), sand-based cards, and dark forest green borders.
- **Dynamic Gradients**: Rich ambient background gradients that transition smoothly as your system brightness changes.

---

## 🚀 Key Features

| Feature | Description |
| :--- | :--- |
| **📂 Category & Folder Filtering** | Instantly filter both tasks and notes by customizable folders (Work, Personal, Shopping, Ideas, Others). |
| **👋 Time-Aware Greetings** | Greets users dynamically (Good Morning, Good Afternoon, Good Evening) based on the device's actual time. |
| **✏️ Offline Profile Customization** | Edit and save your profile name locally inside a persistent shared preference manager (no internet required). |
| **🎨 Note Style Selector** | Customize individual notes with rich horizontal pastel color selectors. |
| **🔄 Interactive Swiper Cards** | View notes on an elegant, gestural Card Swiper layout that responds to swipes and taps. |
| **🔔 Smart Local Reminders** | Schedule local notifications for tasks—automatically cancelled when tasks are toggled complete. |
| **📦 100% Offline-First Caching** | Leverages optimized Hive database adapters for ultra-fast, local data storage and seamless security. |

---

## 🛠️ Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) v3.10 or higher
- [Dart](https://dart.dev/get-dart) — bundled with Flutter

### Installation & Launch

**1. Clone this repository**
```bash
git clone https://github.com/varma977/parchment_notes.git
```

**2. Navigate to the project root directory**
```bash
cd parchment_notes
```

**3. Fetch package dependencies**
```bash
flutter pub get
```

**4. Generate database schema adapters**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**5. Launch on device / simulator**
```bash
flutter run
```

---

## 🏗️ Clean Architecture

The app follows **Clean Architecture & MVVM** rules to guarantee maintainability and separation of concerns:

- **Data Layer**: Hive model definitions, schema-migrated local datasources, and backward-compatible model mappers.
- **Domain Layer**: Clean, framework-agnostic business logic Entities and isolated Use Case triggers.
- **Presentation Layer**: Robust BLoC state machines (`TodoBloc`, `NoteBloc`) communicating through streams to keep layouts responsive.

---

## 🔑 Automatic Android App Signing

We've automated release compilations. To compile a fully-signed release Android App Bundle (`.aab`):

1. Put your generated keystore signature `key.jks` in `android/app/`.
2. Ensure `android/key.properties` is configured:
   ```properties
   storePassword=localhostnoteskey
   keyPassword=localhostnoteskey
   keyAlias=key
   storeFile=key.jks
   ```
3. Run compilation:
   ```bash
   flutter build appbundle
   ```

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
