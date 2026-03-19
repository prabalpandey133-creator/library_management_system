# Library Management Mini System (Firebase Version)

This Flutter project implements:

- Firebase Email/Password Authentication
- Google Sign-In
- Firestore cloud storage for books
- Book CRUD (Add, Edit, Delete)
- Issue / Return status toggle
- Responsive UI for mobile / tablet / desktop
- Named routes
- Clean folder structure
- Images stored in `assets/images`

## Folder Structure

```text
assets/
  images/
    image1.jpg
    image2.jpg

lib/
  main.dart
  firebase_options.dart
  models/
    user_model.dart
    book_model.dart
  services/
    api_service.dart
    local_storage_service.dart
    firebase_service.dart
  screens/
    auth/
      login_screen.dart
      register_screen.dart
    home/
      home_screen.dart
  routes/
    app_routes.dart
  widgets/
    auth_shell.dart
    book_card.dart
    book_form_dialog.dart
```

## Packages Used

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `google_sign_in`
- `provider`
- `shared_preferences`
- `crypto`

## Important Setup

This project includes a placeholder `firebase_options.dart` file.
Before running, replace it with your real Firebase configuration.

### 1. Create Firebase Project
- Open Firebase Console
- Create a new project
- Enable **Authentication**
  - Email/Password
  - Google Sign-In
- Create **Cloud Firestore** database

### 2. Configure FlutterFire
Run:

```bash
flutter pub get
flutterfire configure
```

This will generate the real Firebase config file.
You can also manually replace the placeholder values in `lib/firebase_options.dart`.

### 3. Firestore Collection
Create collection:

```text
users
books
```

Book document example:

```json
{
  "title": "Atomic Habits",
  "author": "James Clear",
  "isbn": "123456789",
  "quantity": 3,
  "isIssued": false,
  "imagePath": "assets/images/image1.jpg",
  "createdAt": "timestamp"
}
```

## Run Project

```bash
flutter pub get
flutter run
```

## Build for Web

```bash
flutter build web
```

## Deploy on Netlify

1. Run `flutter build web`
2. Upload the `build/web` folder to Netlify
3. Add redirect support if needed

Create `build/web/_redirects` with:

```text
/* /index.html 200
```

## Deploy on Vercel

1. Run `flutter build web`
2. Upload `build/web`
3. Add a rewrite configuration if route refresh fails

Example `vercel.json`:

```json
{
  "rewrites": [{ "source": "/(.*)", "destination": "/index.html" }]
}
```

## Notes

- Password validation is applied on forms.
- A SHA-256 hash is stored in the user document for assignment-style encrypted storage reference.
- Firebase Authentication still securely manages the real password flow.
- The UI is responsive and uses consistent theme colors.
