# Task Management App - Flodo AI Assignment

## 🔗 Quick Access
- 🎥 Demo Video: <https://drive.google.com/file/d/1TtPzvtEP3sYt2BpWius82kgSZoHznhXu/view>

## 📋 Assignment Info
- Track Chosen: Track B – Mobile Specialist
- Stretch Goal: Debounced Autocomplete Search with Text Highlighting

## 🚀 Features Implemented

### ✅ Core Features

#### Task fields:
- Title, Description, Due Date
- Status (To-Do, In Progress, Done)
- Blocked By (optional task dependency)

#### CRUD Operations:
- Create, Read, Update, Delete tasks

#### Blocking System:
- Blocked tasks are greyed out
- Disabled interactions
- Automatically enabled when dependency is completed

#### Draft Feature:
- Auto-saves form data
- Restores data when user returns

#### Search & Filter:
- Search by title
- Filter by status

#### Loading State:
- 2-second delay for create/update
- Loading indicator + button disabled

### 🌟 Stretch Goal

#### Debounced Autocomplete Search
- 300ms debounce
- Instant UI updates
- Highlighted matching text

## 🛠️ Tech Stack
- Flutter & Dart
- Hive (Local Database)
- Provider (State Management)
- MVVM Architecture

## ⚙️ Setup Instructions

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd task_manager_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### 🌐 Web (Recommended for Demo)
```bash
flutter run -d chrome
```

#### 📱 Android
```bash
# Ensure Android device/emulator is connected
flutter devices
flutter run -d android
```

#### 💻 Windows
```bash
# Ensure Windows development environment is set up
flutter run -d windows
```

## 🚀 Build Instructions

### Web Build (For Demo Video)
```bash
flutter clean
flutter pub get
flutter build web --release
```
Output: `build/web/` directory

### Android Build
```bash
# APK for direct installation
flutter build apk --release

# App Bundle for Play Store
flutter build appbundle --release
```

### Windows Build
```bash
flutter build windows --release
```

## 🤖 AI Usage Report

### Helpful AI Prompts
1. **"Implement debounced search with 300ms delay in Flutter using Provider"**
2. **"Create RichText highlighting for search terms in Flutter"**
3. **"Implement Hive database with proper adapters in Flutter"**
4. **"Create professional UI theme system in Flutter"**

### AI Code Quality Experience
- **Good Results**: Architecture patterns, state management, UI components
- **Minor Issues**: Some generated code needed refinement for edge cases
- **Fixes Applied**: Improved error handling, optimized performance, enhanced UI consistency

### ⭐ Technical Decision I’m Proud Of

I handled circular task dependencies using a user-friendly approach.

Instead of blocking users with errors:
- I added a global “Unblock All” option
- Users can quickly recover from incorrect task dependencies

This ensures:
- Better UX
- No broken app state
- Full user control

## 📊 Project Structure

```
lib/
├── models/
│   └── task_model.dart          # Task data model with Hive annotations
├── viewmodels/
│   └── task_viewmodel.dart      # State management with Provider
├── views/
│   ├── task_list_view.dart      # Main task list screen
│   └── task_form_view.dart      # Task creation/editing screen
├── widgets/
│   └── task_card_widget.dart    # Reusable task card component
├── services/
│   ├── hive_service.dart        # Database operations
│   └── draft_service.dart        # Draft persistence
└── utils/
    ├── app_theme.dart           # Design system and styling
    └── app_constants.dart       # App-wide constants
```

## ✅ Summary
- All core requirements implemented
- Track B completed with high UI/UX focus
- Stretch goal successfully implemented
- Clean architecture and smooth performance
---

**Built with ❤️ using Flutter**  

