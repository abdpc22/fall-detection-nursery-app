# Senior Nursery

A Flutter + Firebase app for a nursing-home / elderly-care setting. Doctors,
caretakers, patients and an admin each get their own home screen. It includes
role-based patient lists, a shared event calendar, one-to-one chat, video calls
and an AI motion-detection screen for patients.

## Features by role

| Role | What they can do |
|---|---|
| **Admin** | Browse doctors / caretakers / patients, create accounts, assign a doctor or caretaker to a patient |
| **Doctor** | See their own patients, add events to a patient's calendar, chat and video-call patients, edit their profile (about, degrees) |
| **Caretaker** | One calendar with the events of all their patients, patient list, open a single patient's calendar |
| **Patient** | Own calendar (add / edit / delete events, repeats, reminders), chat with their doctor and caretaker, AI motion detection, medical records |

## Tech stack

- Flutter / Dart (SDK `>=3.4.3`)
- Firebase: Authentication, Cloud Firestore, Storage, Messaging (token only)
- `provider` for dependency injection, `table_calendar`, `agora_uikit` (video),
  `camera` + `web_socket_channel` (AI), `flutter_local_notifications` (reminders, in progress)

## Project layout

```
lib/
  main.dart                 app start-up, providers, theme
  config/app_config.dart    Agora keys, AI server address, Firestore limits
  models/app_user.dart      AppUser model + Roles constants
  component/                Event / Msg models and reusable widgets
                            (UserGridView, UserInfoPage, RoleShell, ...)
  Services/
    auth/                   AuthService (login state + cached profile), AuthGate
    user/user_service.dart  all reads/writes of `users` + Storage uploads
    event/event_service.dart events: month query, create/update/delete, repeats
    chat/ChatService.dart   send + stream messages
    migration/              one-time old -> new database conversion
    Notification/           local notifications (work in progress)
  pages/                    one folder per role + shared screens
  utils/helpers.dart        chunked(), commitInBatches(), showSnack(), LoadingView
test/                       unit tests for the repeat-event logic
firestore.indexes.json      composite indexes the calendar needs
```

## How data is organised (Firestore)

```
users/{uid}
  uid, email, displayName, role (admin|doctor|patient|caretaker)
  photoUrl, profession, about, token
  degrees: [url]            doctors
  medicalRecords: [url]     patients
  doctorId, caretakerId     patients: who looks after them

events/{eventId}            one document per occurrence
  title, description, location, startTime, endTime
  patientId                 whose calendar it is on
  createdBy, repeat, reminderMinutes
  seriesId                  shared by all occurrences of a repeating event

ChatRooms/{uidA_uidB}/messages/{id}     (ids sorted, so one room per pair)
  senderID, senderEmail, receiverID, message, timestamp
```

The patient owns the relationship (`doctorId` / `caretakerId`); a doctor's or
caretaker's patient list is a query on those fields. A doctor adding an event
for a patient therefore shows up on the patient's **and** the caretaker's
calendar automatically.

Performance rules the code follows: one-time reads instead of live listeners
(chat is the only live stream, limited to the latest 50 messages), the signed-in
profile is loaded once and cached, and the calendar loads one month at a time.

## Getting started

1. Install Flutter and run `flutter pub get`.
2. The app is already linked to the Firebase project `senior-d2e03`
   (`android/app/google-services.json`, `lib/firebase_options.dart`).
   To use your own project run `flutterfire configure`.
3. Run on an Android emulator: `flutter run`
   (the AI screen reaches the host machine through `10.0.2.2`).

### One-time Firestore setup

- **Indexes:** `firebase deploy --only firestore:indexes` (needs the Firebase CLI),
  or open the link Firestore prints the first time you open the calendar.
- **Existing data from the old layout:** uncomment `SchemaMigration(...).run()`
  in `lib/main.dart`, run the app once, then comment it out again.

### Configuration

Everything configurable lives in `lib/config/app_config.dart`:
Agora app id / channel / temporary token, the AI server address, and the
Firestore limits. Agora temporary tokens expire after about 24 hours.

### AI server

The AI screen talks to a separate motion-detection server (HTTP + WebSocket on
port 8000). It is not part of this repository.

## Tests

```
flutter analyze
flutter test
```

## Known limitations / ideas

- Event reminders are stored but not scheduled yet (`NotificationService` is ready for it).
- Push notifications would need a server (e.g. a Cloud Function); only the device token is saved.
- Firestore security rules are not part of this repo and should be tightened before real use.
- Never commit the Firebase service-account key (`*serverkey.json` is git-ignored).
