# NoirBite

NoirBite is a Flutter recipe discovery app with a black background and warm gold accents.

**Student:** Manish Mahato  
**Student ID:** 2024991175  
**Course:** Mobile App Design

## Features
- Browse recipe categories and non-Korean meals from TheMealDB
- Exclude Korean cuisine from category results, search, recipe details, saved favorites, and random recipes
- Search recipes by name
- View recipe photos, category, cuisine/area, ingredients, measurements, and instructions
- Save and remove favorite recipes; favorites are stored locally
- Home, Search, and Favorites navigation
- Surprise Me random recipe
- Loading, error, and retry states
- Dark black-and-gold theme

## Technology
- Flutter and Dart
- TheMealDB public API: https://www.themealdb.com/api.php
- http for API requests
- shared_preferences for locally saved favorites

## Run on macOS
1. Install Flutter and Xcode (for iOS Simulator), or Android Studio (for Android emulator).
2. In Terminal, run:

   ```bash
   git clone https://github.com/manishmahato833-ctrl/mobile_app_2024991175.git
   cd mobile_app_2024991175
   flutter create --platforms=ios,android .
   flutter pub get
   ```

3. Open the iOS Simulator from Xcode, or launch an Android emulator from Android Studio.
4. Run:

   ```bash
   flutter devices
   flutter run
   ```

## Build
- iOS Simulator: `flutter build ios --simulator`
- Android APK: `flutter build apk`

## Before submission
- Run and test the app on an emulator or device.
- Take screenshots of the home, recipe details, search, and favorites screens.
- Be ready to explain the API service, Meal model, navigation, and favorites code during the exam.
- Keep `.gitignore` in the repository and commit your changes regularly.

Recipe data and images are provided by TheMealDB. This is a student project.
