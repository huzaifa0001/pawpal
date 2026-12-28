# PawPal

A shared pet care app for families. CS4193 Mobile Application Development, Assignment 3.

Huzaifa Akbar (BCS233193), Huzaifa Bin Naseer (BCS233074), Areeba Mustaneer (BCS233187)

## Run it

You need Flutter 3.22 or newer, and an Android emulator or phone.

1. Unzip the project and open a terminal in the `pawpal` folder.
2. Create the Android and iOS folders. This is needed once and keeps the existing code:

   ```
   flutter create . --project-name pawpal --platforms android,ios
   ```

3. Get the packages and start the app:

   ```
   flutter pub get
   flutter run
   ```

Run the unit tests with `flutter test`.

For iOS, add `NSPhotoLibraryUsageDescription` with a short reason to `ios/Runner/Info.plist`.

On Flutter 3.47 or newer, `flutter analyze` prints notes that `material.dart` is moving to a new package. They are not errors, and the import still works on older versions.

## Folder structure

| Folder | Contents |
| --- | --- |
| `lib/screens` | The 13 screens from Assignment 2 |
| `lib/widgets` | Reusable buttons, text fields, cards, page layout, dialogs |
| `lib/models` | One class for each item in the Data List |
| `lib/services` | SQLite, app state, photos, password hashing |
| `lib/constants` | Figma colours, text styles, fixed values |
| `lib/routes` | Named routes |
| `lib/utils` | Form validators, date and time text |
| `assets` | Photos, logo, Poppins font |
| `test` | Unit tests |

## Navigation

| From | Action | To |
| --- | --- | --- |
| Splash | app opens | Login |
| Login | Sign Up | Registration |
| Login | Log In | Home |
| Registration | Register | Create or Join Family |
| Create or Join Family | Create or Join | Home |
| Home | Pets, Family, History | Pet List, Family Members, History |
| Home | bell icon, profile icon | Notifications, Profile and Settings |
| Pet List | tap a pet | Pet Profile |
| Pet List | Add a pet, or Edit in a pet's menu | Add or Edit Pet |
| Pet Profile | Add Task, or Edit in a task's menu | Add Task |
| Profile and Settings | Log Out | Login |

Back returns to the previous screen. Two cases the diagram does not cover:

- After registering, Back from Create or Join Family goes to Login, so the same account is not registered twice.
- Someone who logs in without a family yet goes to Create or Join Family first.

## Database

SQLite (`sqflite`), file `pawpal.db`.

| Data List | Table | Main columns |
| --- | --- | --- |
| User | `users` | name, email, password hash and salt, photo |
| Family | `families` | name, invite code (members are users with this `family_id`) |
| Pet | `pets` | name, type, photo, age, care notes |
| Task | `tasks` | name, pet, time |
| Task Record | `task_records` | task, date, done by, done at |
| Notification | `notifications` | message, pet, created at |

- Create, read, update and delete work for pets and tasks. Ticking a task creates a task record, and Undo deletes it.
- Deleted pets and tasks are hidden with `deleted_at`, so past days stay complete in History.
- A task can have only one record per day, so it cannot be done twice.

## Limits

- Data is stored on one phone. Family members share it by logging in on that phone. Live updates between phones would need an online database such as Firebase.
- Reminders appear inside the app, on Home and in Notifications. They are not phone notifications.
