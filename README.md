# Manish's Recipe App

A Flutter recipe discovery app with an original implementation inspired by the feature set of the RASA example.

**Student:** Manish Mahato  
**Student ID:** 2024991175  
**Course:** Mobile App Design

## Features
- Browse recipe categories and meals
- Search recipes by name
- View photos, category, origin, ingredients, measurements, and instructions
- Save and remove favorites; favorites persist locally
- Home, Search, and Favorites navigation
- Surprise Me random recipe
- Loading, error, and retry states

## Technology
- Flutter and Dart
- TheMealDB public API: https://www.themealdb.com/api.php
- http for network requests
- shared_preferences for local favorites

## Run on your MacBook
1. Install Flutter and Xcode (for iOS Simulator), or Android Studio (for Android emulator).
2. Open Terminal and run:

   git clone https://github.com/manishmahato833-ctrl/mobile_app_2024991175.git
   cd mobile_app_2024991175
   flutter create --platforms=ios,android .
   flutter pub get

3. Open the iOS Simulator from Xcode, or launch an Android emulator from Android Studio.
4. Check available devices and start the app:

   flutter devices
   flutter run

## Build
- iOS Simulator: flutter build ios --simulator
- Android APK: flutter build apk

## Screenshots
After running the app, capture screenshots of the home page, recipe details, and favorites/search pages. Add them to a screenshots folder before submission.

Recipe data and images are provided by TheMealDB. This is an independent student project.
