# 🎥 RandomBoxd 🍿


<p align="center">
  <img src="screenshots/randomboxd-logo.png" width="200" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Compose-Multiplatform-4285F4?logo=jetpackcompose&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-blue?logo=apple&logoColor=white" />
  <img src="https://img.shields.io/badge/License-Apache%202.0-green?logo=open-source-initiative&logoColor=white" />
  <a href="https://github.com/Nacchofer31/RandomBoxd/actions/workflows/pr-checks.yml">
    <img src="https://github.com/Nacchofer31/RandomBoxd/actions/workflows/pr-checks.yml/badge.svg?branch=master" alt="PR Checks" />
  </a>
  <a href="https://codecov.io/gh/Nacchofer31/RandomBoxd">
    <img src="https://codecov.io/gh/Nacchofer31/RandomBoxd/branch/master/graph/badge.svg" alt="Coverage" />
  </a>
</p>

RandomBoxd is a **Compose Multiplatform** project designed to fetch a random movie from a Letterboxd user's **watchlists** or **custom lists**. This app is built for **Android** and **iOS** devices. 📱🎬

## 📲 Download

- **Android** (phones & tablets): Available now on [Google Play](https://play.google.com/store/apps/details?id=com.nacchofer31.randomboxd).
- **iOS** (iPhone & iPad): Coming soon to the App Store.

## ✨ Features
- 🎲 Fetch a random movie from a Letterboxd user's **watchlist** or **custom lists**.
- 📱 Supports **Android** and **iOS** platforms.
- 🔗 Seamless deep linking with the **Letterboxd** app.
- 🔍 Intuitive user search functionality. 
- 🏷️ Stores and displays previously entered UserNames locally via **Room**, shown as tappable tags for quick reuse or deletion.
- ∩∪ **Intersection & Union** → Combine multiple users' watchlists and pick a random movie either from their **shared movies** (Intersection) or from the **merged pool** (Union).
- 🎭 **Genre Filters** → Narrow results to one or more genres at once. Works in both single-user and multi-user modes.
- 🔎 **User List Autocomplete** → Type `username/` to browse that user's custom lists and pick the source of your next random movie from the results.
- 🕘 **Pick History** → Every pick is saved locally, so you can review past rolls, filter by favorites, and clear the list anytime.
- 🔄 **Reroll** → Get another random pick instantly from the already-fetched pool, with no extra network requests.
- 🧭 **Discover Popular Lists** → Browse trending Letterboxd lists from the chip row and use any of them as the source for your next pick.
- 🏆 **Tournament Mode** → Turn your results into a knockout bracket of 2 to 32 films and pick the winner of every head-to-head match until one film is crowned champion — it then lands on your main screen as the current pick.
- 📤 **Share as Image** → Turn any pick into a branded share card with the poster, title and year, ready to post on social media. Available from the pick screen and the history screen.
- 🎓 **Guided Onboarding** → New users get a 7-page walkthrough covering search, multi-user modes, genre filters, history and tournaments.

## 🧙‍♂️ Watch the Magic

<p align="center">
  <img src="screenshots/randomboxd-demo.gif" width="250" />
</p>

## 🏗️ Project Architecture
This project follows the **Clean Architecture** principles to ensure a scalable and maintainable codebase.
For a detailed breakdown of layers, patterns, conventions, and technical decisions, see the [Architecture Document](ARCHITECTURE.md).

## 🏛️ KMP Structure
- **`/androidApp`** is the **Android application entry point** (`com.android.application`). It holds the `MainActivity`, `Application`, manifest, launcher icons and splash theme, and depends on `composeApp`.
  - `src/main` contains the Android-specific entry point code and resources.

- **`/composeApp`** is the **shared Kotlin Multiplatform library** (`com.android.kotlin.multiplatform.library`) consumed by the **Compose Multiplatform** app.
  - `commonMain` contains code common for all targets.
  - Other folders include platform-specific code (e.g., `androidMain` for Android, `iosMain` for iOS-specific code).
  - `commonTest` holds the shared unit tests and `androidDeviceTest` the Android UI (instrumented) tests.

- **`/iosApp`** contains iOS applications.
  - Even if you're sharing UI with **Compose Multiplatform**, this folder is the **entry point** for the iOS app.
  - This is also where you can add **SwiftUI** code if needed.

## 🔧 Tech Stack
- **Compose Multiplatform (CMP)** - Shared logic for Android and iOS with Compose.
- **Jetpack Compose** - UI for Android.
- **Ktor** - Network requests.
- **Coroutines & Flow** - Asynchronous programming.
- **Koin** - Dependency Injection.
- **Coil** - Image loading.
- **Room** - Database.
- **Ksoup** - HTML parsing.
- **Navigation Compose** - Jetpack Compose navigation.
- **Kotlinx Serialization** - JSON serialization.
- **Spotless** - Code formatting.
- **JUnit 4** - Unit testing.
- **Turbine** - State testing.
- **Jacoco** - Code coverage.

## 🌍 Localization Support

RandomBoxd is built with **full localization support**, allowing the app to be translated into **any language**.
- 🏳️ Uses Kotlin Multiplatform's localization tools for seamless translations.
- 📝 Supports dynamic text updates based on user preferences.
- 🌐 Easily adaptable for different regions and languages.
- 🗺️ Ships with **13 languages** out of the box: English, Español, Català, Galego, Deutsch, Français, Italiano, Português, Русский, العربية, हिन्दी, 日本語 and 简体中文.


## ✅ Testing

RandomBoxd's **codebase** is **tested** with:
- 🧪 **JUnit 4** for unit tests.
- 🌊 **Turbine** for verifying Kotlin Flow emissions and state changes.
- 🔌 **Ktor Client Mock** for mocking and testing network requests.
- 📈 **Jacoco** to measure and ensure code coverage across the project.

## 📸 Screenshots

### 🤖 Android
<p align="center">
  <img src="screenshots/android-randomboxd-1.png" width="200" />
  <img src="screenshots/android-randomboxd-2.png" width="200" />
</p>

### 🍏 iOS
<p align="center">
  <img src="screenshots/ios-randomboxd-1.png" width="200" />
  <img src="screenshots/ios-randomboxd-2.png" width="200" />
</p>

## 🔍 Search user lists & Deeplinking

Type `username/` after a valid user and RandomBoxd will load that user's custom lists as you type, letting you autocomplete the source for your next pick.

<p align="center">
  <img src="screenshots/search-user-list-1.png" width="200" />
  <img src="screenshots/search-user-list-2.png" width="200" />
</p>

## 🧭 Discover Popular Lists

Not sure where to start? Tap the **Discover** chip at the left of the user tags row to browse **trending Letterboxd lists**.

- **Scroll the dropdown** → swipe through the popular lists to load more pages.
- **Pick one** → tapping a list fills the search field with `username/list-slug`, so your next random movie comes straight from it.

## 🔄 Reroll

Don't like the pick? Hit **Reroll** and RandomBoxd shuffles through the **already-fetched results** instantly — no new network request, no waiting. Every roll is also saved to your history.

## 🔗 Intersection & Union of Users' Watchlists
RandomBoxd allows you to combine multiple users' **watchlists** by holding the `Submit` button or selecting multiple user tags.  
From there, a single random movie is chosen based on two available modes:

- **∩ Intersection** → Selects only movies that are present in **every selected user's watchlist**.  
- **∪ Union** → Combines all movies from the selected users' watchlists and randomly picks one from the full collection.  

<p align="center">
  <img src="screenshots/intersection-users.png" width="200" />
  <img src="screenshots/union-users.png" width="200" />
</p>

## ✍️ See Previous UserName Prompts
<p align="center">
  <img src="screenshots/user-name-list.png" width="200" />
</p>

## 🎭 Genre Filters
RandomBoxd lets you narrow your random pick to specific genres using the **Genre** button next to the search bar.  
Select one or more genres and the app will only consider movies that match your selection:

- **Single genre** → e.g. only Horror movies from your watchlist.
- **Multiple genres** → combines genres so any matching movie can be picked.
- **Reset anytime** → clear the filter with one tap to go back to the full list.

Works seamlessly with both **single-user** and **multi-user** (Intersection & Union) modes.

## 📤 Share a Pick as an Image
RandomBoxd lets you turn any random pick into a **branded share card** you can post on social media.  
The card includes the poster, title, year and the RandomBoxd branding with a Google Play badge.

- **From the pick screen** → tap the **Share** button next to Reroll.
- **From the history screen** → tap the **Share** icon below the favorite button on any pick.

A preview lets you review the card before sharing it through the system share sheet.

## 🏆 Tournament Mode

Turn your results into a **knockout bracket** and let the films face off until only one is left. Start it from the 🏆 button (with a badge showing how many results are available) next to the search bar.

- **Choose the bracket size** → 2, 4, 8, 16 or 32 films compete.
- **Pick every winner** → each match shows two posters; tap the one you want to advance.
- **Follow the rounds** → a summary after each round shows who's still in, from the first round to the final.
- **Crown a champion** → when the final match is decided, the champion is celebrated — and going back shows it as the current pick on your main screen, with its poster ready to open on Letterboxd or share as an image.

Works with any search mode: a single watchlist, a user list, or combined users in Intersection/Union mode. Tournament winners are saved to your history too.

## 🚀 Getting Started
1. Clone the repository:
   ```sh
   git clone https://github.com/Nacchofer31/RandomBoxd.git
   ```

2. Open the project in **Android Studio (latest version with [CMP Plugin](https://www.jetbrains.com/compose-multiplatform/))**.
3. Run on an **Android Emulator** or an **iOS Simulator**.
   <img src="screenshots/run-config.png" width="400" />
4. Run spotless commmands:
   ```sh
   ./gradlew spotlessApply
   ```
5. Generate jacoco reports:
   ```sh
   ./gradlew :composeApp:jacocoTestReport
   ```
6. Start selecting random movies from Letterboxd lists! 🎞️

## 🤝 Contributing
Feel free to **open issues** or **submit pull requests** to improve the project. 🛠️

## 📜 License
This project is licensed under the **Apache License 2.0**. See the [LICENSE](LICENSE) file for details.

---
Enjoy **RandomBoxd** and never struggle to pick a movie again! 🎬🍀