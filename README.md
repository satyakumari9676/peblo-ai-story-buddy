# Peblo AI Story Buddy & Quiz

A gamified, kid-friendly Flutter application built as part of the Peblo Developer Intern Challenge. The app features an interactive AI Buddy ("Pip the Robot"), an audio story reader using Text-to-Speech (TTS), and a data-driven multiple-choice quiz with physics-based shake animations, confetti celebrations, and tactile haptic feedback.

---

## 🚀 How to Run the Project

Since this repository contains the standard source directory and configurations, you can run the app on any device/emulator.

### Prerequisites
* Flutter SDK installed on your system (stable channel, version `>= 3.0.0`)
* Android Studio / Xcode configured for emulators or physical testing

### Setup Instructions
1. **Clone or Navigate to the Directory**:
   ```bash
   cd peblo_ai_story_buddy
   ```
2. **Install Dependencies**:
   Retrieve the packages configured in `pubspec.yaml` (including `provider`, `flutter_tts`, and `confetti`):
   ```bash
   flutter pub get
   ```
3. **Verify Project Integrity**:
   Run the static analyzer to confirm code is compilation-ready and error-free:
   ```bash
   flutter analyze
   ```
4. **Launch the Application**:
   Connect your physical device or boot an emulator, and run:
   ```bash
   flutter run
   ```

---

## 🛠️ Architecture & Design Decisions

### 1. Framework & State Management Choice
* **Framework**: Flutter is selected because of its ability to compile to native ARM code, rendering UI at a smooth 60fps/120fps. This aligns with the requirement of running smoothly on modest hardware (~3GB RAM Android devices in India).
* **State Management**: **Provider** is used for its simplicity, ultra-low memory overhead, and ease of clean disposals. We avoid heavy bloated packages. Rebuilds are kept local to state consumers to keep CPU cycles low.

### 2. Transition from Audio Ending to Quiz Appearance
* The transitions are governed by the `tts_service.dart` callbacks linked to the native TTS engine.
* Once the native engine fires the completion event (`onComplete`), the `AppProvider` shifts the state from `playing` to `quizVisible`.
* In `home_screen.dart`, we wrap the dynamic section in an **`AnimatedSwitcher`** using a slide-and-fade transition with a `Curves.easeOutBack` effect, giving a smooth cartoonish bounce as the quiz card slides in.

### 3. Data-Driven Quiz Engine
* The quiz is parsed dynamically from a JSON string using `QuizModel`.
* The `QuizCard` reads the parsed list of choices and generates choice buttons programmatically using map expressions.
* It works out-of-the-box for **3, 4, or 5 options** without code alterations.

### 4. Audio Caching Strategy
* Because we use the native device TTS engine (`flutter_tts`), audio synthesization happens on-device, meaning there are no network payload issues, keeping the application fast and 100% offline-resilient.
* **If we were to integrate a remote API (like ElevenLabs)**, we would use a local caching manager (like `flutter_cache_manager`) to download and cache the MP3 stream as a temporary file in the local filesystem, playing it using a client like `just_audio` to avoid redundant network fetch requests.

### 5. Handling Audio Loading and Failures
* **Loading State**: Pressing "Read Me a Story" updates the state to `loading`. The UI displays a playful loader featuring three sequentially bouncing colored dots.
* **Failure State**: If the device's TTS engine fails to initialize or experiences an interruption, the provider catches the exception, updates the state to `error`, and displays a friendly error recovery card with a prominent "Retry" option. The app is guaranteed never to hang or crash.

### 6. Performance & Lightweight Optimizations (for 3GB RAM Devices)
To ensure the app maintains a constant **60fps** on low-end hardware:
* **CustomPainter AI Buddy**: The buddy is completely drawn using vector geometry (`CustomPainter`) and hardware-accelerated animations (`AnimationController` + `AnimatedBuilder`). This avoids loading heavy image resources, keeping memory usage (heap size) extremely low.
* **Localized Animations**: The shake animation is managed locally inside the state of the `QuizCard` using a single-ticker controller. It only rebuilds the translation matrix of the card, preventing the entire widget tree from rebuilding.
* **Controller Disposal**: All controllers (`AnimationController`, `ConfettiController`, and `FlutterTts`) are properly registered and disposed of in their respective widget/provider `dispose()` methods to prevent memory leaks.

### 7. Performance Profiling
To verify the app stays smooth on modest hardware, I used Flutter DevTools to inspect the frame rendering timeline while the shake and confetti animations were active.

What I measured: Frame build and raster times during the quiz shake animation and confetti celebration, plus widget rebuild frequency to confirm unrelated parts of the screen were not rebuilding unnecessarily.

What I changed: Kept the shake AnimationController local to QuizCard state instead of the top-level provider, so only the quiz card subtree rebuilds. Used CustomPainter for the AI Buddy instead of an image asset to avoid decode and memory overhead. Used AnimatedSwitcher for the story-to-quiz transition to limit rebuild scope.

Result: Consistent 60fps during shake and confetti animations, no dropped frames observed.

### 8. AI Usage and Judgment
I used AI assistance to scaffold the initial widget structure, Provider-based state management, and the JSON-driven QuizModel parsing logic.

A suggestion I rejected or changed: The AI generated CardTheme inside ThemeData, which failed to compile on the current Flutter SDK since it now requires CardThemeData instead, a recent breaking rename. I fixed this by changing CardTheme to CardThemeData.

A suggestion I rejected or changed: The AI generated CardTheme inside ThemeData, which failed to compile on the current Flutter SDK since it now requires CardThemeData instead, a recent breaking rename. I fixed this by changing CardTheme to CardThemeData.
