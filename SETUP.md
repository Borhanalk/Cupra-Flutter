# Infinity מותגים - Setup Guide

## Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK (comes with Flutter)
- Android Studio / Xcode (for iOS development)
- VS Code or Android Studio (recommended IDE)

## Installation Steps

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate Localization Files** (if needed)
   ```bash
   flutter pub run easy_localization:generate -S assets/translations -O lib/generated -o locale_keys.g.dart -f keys
   ```

3. **Run the App**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── app/                    # App configuration
│   ├── app.dart           # Main app widget
│   ├── router/            # Navigation setup
│   └── theme/             # App theme
├── core/                   # Core functionality
│   ├── constants/         # App constants
│   ├── models/            # Data models
│   ├── providers/         # Riverpod providers
│   ├── utils/             # Utility functions
│   └── widgets/           # Reusable widgets
└── features/               # Feature modules
    ├── auth/              # Authentication
    ├── cart/              # Shopping cart
    ├── categories/        # Categories
    ├── checkout/          # Checkout process
    ├── home/              # Home screen
    ├── onboarding/       # Onboarding screens
    ├── orders/            # Order management
    ├── products/          # Product screens
    ├── profile/           # User profile
    └── splash/            # Splash screen
```

## Features

- ✅ Multi-language support (English, Arabic, Hebrew)
- ✅ Clean Architecture
- ✅ Riverpod state management
- ✅ GoRouter navigation
- ✅ Responsive design
- ✅ Luxury black/white/gold theme
- ✅ Complete e-commerce flow

## Testing

The app uses fake local JSON data for products and categories. All data is stored in:
- `assets/data/categories.json`
- `assets/data/products.json`

## Notes

- Cart and orders are stored in memory (will be lost on app restart)
- Authentication is mock-based (no real backend)
- Images are loaded from Unsplash URLs
