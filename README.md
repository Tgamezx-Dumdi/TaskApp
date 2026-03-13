# TaskFlow Flutter App

A clean and simple Flutter productivity app with:
- task creation
- priority levels
- due dates
- category tags
- search and filtering
- local persistence using `shared_preferences`
- light and dark theme toggle
- dashboard stats

## Screens
- Home dashboard
- Add/Edit task
- Settings

## Run locally
1. Create a Flutter project shell if needed:
   ```bash
   flutter create .
   ```
2. Get packages:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## Build release
### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle
```

### iOS
```bash
flutter build ipa
```

## Suggested bundle identifiers
- `com.dumiduranaweera.taskflow`
- `com.dumidu.taskflowapp`

## Folder structure
```text
lib/
  main.dart
  models/task_item.dart
  screens/add_edit_task_screen.dart
  screens/home_screen.dart
  screens/settings_screen.dart
  services/task_storage_service.dart
  widgets/empty_state_card.dart
  widgets/task_card.dart
```

## Notes
- The app saves data locally on the device.
- This repo is designed to be a strong GitHub portfolio project starter.
- You can later connect Firebase, Supabase, or your own backend.
