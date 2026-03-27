# VoiceCaller — Auto-Dial Voice Broadcaster
### Flutter Android App

A personal auto-dialer app that uses your phone's SIM to call groups of contacts
and deliver pre-recorded voice messages. Tracks who answered, generates Excel reports.

---

## Features
- ✅ **Contact Groups** — Create multiple groups by picking from your phone contacts
- ✅ **Voice Notes** — Record directly in-app, store up to 5 named recordings
- ✅ **Schedule Campaigns** — Pick group + voice note + date/time, configure interval & retries
- ✅ **Auto Retry** — Automatically retries unanswered contacts after a set delay
- ✅ **Call Tracking** — Tracks answered/no-answer, message % played per contact
- ✅ **Excel Reports** — Download full .xlsx report with per-contact detail + summary
- ✅ **Beautiful UI** — Teal & amber design, Nunito font, animated bottom navigation

---

## Build Instructions

### Prerequisites (install once)

1. **Install Flutter SDK**
   ```
   https://docs.flutter.dev/get-started/install/windows
   ```
   or on Mac/Linux:
   ```bash
   git clone https://github.com/flutter/flutter.git -b stable
   export PATH="$PATH:`pwd`/flutter/bin"
   ```

2. **Install Android Studio**
   - Download from https://developer.android.com/studio
   - Open SDK Manager → install Android SDK 34

3. **Accept licenses**
   ```bash
   flutter doctor --android-licenses
   ```

4. **Verify setup**
   ```bash
   flutter doctor
   ```
   All items should show ✅ (or ⚠️ for optional items only)

---

### Build the APK

```bash
# 1. Navigate to the project folder
cd voice_caller_app

# 2. Get all dependencies
flutter pub get

# 3. Build release APK
flutter build apk --release

# APK will be at:
# build/app/outputs/flutter-apk/app-release.apk
```

---

### Install on Your Phone

**Option A — USB cable:**
```bash
# Enable USB Debugging on your phone:
# Settings → About Phone → tap Build Number 7 times
# Settings → Developer Options → USB Debugging → ON

# Connect phone via USB, then:
flutter install
```

**Option B — Copy APK directly:**
```bash
# After building, copy this file to your phone:
build/app/outputs/flutter-apk/app-release.apk
```
Then open it on your phone (allow "Install from unknown sources" in Settings → Security).

---

## Permissions Required
When you first open the app, grant these permissions:

| Permission | Used For |
|---|---|
| Contacts | Pick contacts to add to groups |
| Phone / Make Calls | Place calls via your SIM |
| Microphone | Record voice notes |
| Call Log | Track call duration for report |
| Storage | Save voice note files & Excel reports |
| Notifications | Show campaign progress notification |

---

## App Screens

### 1. Groups
- Tap **+ New Group** → enter name, pick a color
- Tap **Pick from Contacts** → search & multi-select contacts from your phone
- Groups show contact count; tap to edit, long-press menu to delete

### 2. Voice Notes
- Tap **Record** → tap the mic button to start
- Tap again to stop → preview playback → enter a name → Save
- Max 5 notes; oldest is auto-replaced when you save a 6th
- Tap ••• menu on any note to rename or delete

### 3. Schedule (Campaigns)
- Tap **+ New Campaign** → fill in:
  - Campaign name
  - Select group (tap to choose)
  - Select voice note (tap to choose)
  - Date & time (tap to open picker)
  - Interval between calls (seconds)
  - Max retries for unanswered contacts
  - Retry delay (minutes)
- Tap **Schedule Campaign**
- App opens the phone dialer for each contact in sequence
- After all first-attempt calls, it waits the retry delay and calls unanswered contacts again

### 4. Reports
- Lists all completed campaigns
- Tap any campaign → see full detail:
  - Summary stats (total, attended, missed, full-listen %, partial)
  - Per-contact list with filter tabs (All / Attended / Missed / Full)
  - Tap **Download Excel** → saves & opens share sheet (save to Downloads, send via WhatsApp, email, etc.)

---

## Excel Report Columns
| Column | Description |
|---|---|
| Name | Contact's name |
| Phone | Phone number called |
| Group | Group the contact belongs to |
| Status | ANSWERED / NO_ANSWER / BUSY |
| Attended? | Yes / No |
| Full Listen? | Yes if they heard ≥90% of the message |
| Duration (s) | How long the call lasted |
| Message Played % | Percentage of voice note played |
| Attempts | Which retry attempt this was |
| Called At | Date & time of the call |

Bottom summary rows show totals for each category.

---

## How Call Tracking Works

Since this app uses your regular SIM (not a VoIP API), call tracking is done
by measuring the time from when the dialer opens to when the call ends:

- **Call duration > 5 sec** → marked as **Answered**
- **Message played %** = `(call duration ÷ voice note duration) × 100`
- **Full listen** = message played % ≥ 90%
- **No answer / Busy** = call duration ≤ 5 sec

> **Tip:** For best accuracy, keep your voice note length well-calibrated.
> A 30-second message where the contact hangs up at 20 sec = 67% played.

---

## Troubleshooting

**"Contacts permission denied"** → Go to Settings → Apps → VoiceCaller → Permissions → Contacts → Allow

**"Microphone permission denied"** → Same path → Microphone → Allow

**Call opens but app shows "No Answer"** → The call duration detection depends on Android
  returning control to the app. On some phones, grant "Phone" permission in app settings.

**Excel file not sharing** → Check storage permission is granted; try "Open with" → Files

**flutter doctor shows issues** → Run `flutter doctor -v` for detailed info and follow the fix suggestions

---

## Project Structure
```
voice_caller_app/
├── lib/
│   ├── main.dart              ← App entry, bottom nav shell
│   ├── models/models.dart     ← All data classes
│   ├── db/database_helper.dart← SQLite database (sqflite)
│   ├── utils/app_theme.dart   ← Colors, fonts, theme
│   ├── widgets/
│   │   └── shared_widgets.dart← Reusable UI components
│   └── screens/
│       ├── groups_screen.dart     ← Groups + CreateGroup + ContactPicker
│       ├── voice_notes_screen.dart← Note list + Recording
│       ├── schedule_screen.dart   ← Campaign list + NewCampaign
│       └── reports_screen.dart    ← Report list + Detail + Excel export
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml    ← All permissions declared
│       └── kotlin/.../MainActivity.kt
└── pubspec.yaml               ← All Flutter dependencies
```

---

## Dependencies Used
| Package | Purpose |
|---|---|
| `sqflite` | Local SQLite database |
| `google_fonts` | Nunito font family |
| `flutter_contacts` | Access phone contacts |
| `record` | Audio recording |
| `audioplayers` | Audio playback |
| `url_launcher` | Open phone dialer |
| `excel` | Generate .xlsx files |
| `share_plus` | Share/save Excel files |
| `path_provider` | App file directories |
| `permission_handler` | Runtime permissions |
| `intl` | Date formatting |

---

*Built for personal use. Ensure you have consent from contacts before calling.*
