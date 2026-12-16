# Ikmu Plus Privacy Policy

**Last Updated: December 16, 2026**

---

## Introduction

Ikmu Plus ("the App", package name `com.potatossever.ikmuplus`) is an unofficial mobile campus companion developed for students and faculty of Kaohsiung Medical University (KMU). It provides convenient access to class schedules, home-screen widgets, campus calendar, announcements, campus email, IRS instant response, digital student ID, and campus web links.

We value your privacy and are committed to protecting any personal information involved when using the App. This Privacy Policy explains how your data is handled, what device permissions are used, and the control you have over your information.

## How We Handle Your Data

### 1. KMU Account Credentials & Identity Data

The App requires your KMU Student/Staff ID and password to query your personal schedule, department and year, campus email, IRS sessions, and gate access QR code from official university systems:

- **Sent Directly to Official KMU Servers Only**: Your login credentials are transmitted solely over encrypted HTTPS connections directly to official Kaohsiung Medical University servers (`mbms.kmu.edu.tw`, `wac.kmu.edu.tw`) for authentication and data retrieval.
- **No Developer or Third-Party Backend**: The developer does **not** collect, log, or transmit your account, password, schedule, emails, or academic records to any developer-hosted or third-party server.
- **Local Encrypted Storage**: When you enable "Remember Me", credentials are encrypted and stored locally on your device using system-level secure storage (Android Keystore / iOS Keychain via `flutter_secure_storage`). You can sign out anytime in **Settings** or clear saved data in **Account Center**.

### 2. Local Cache & Preferences

To provide smooth offline access and avoid redundant loading, the App stores the following data **on your device only**:

- UI language preference (Traditional Chinese / English), theme mode (Light / Dark / System), and Material You dynamic color settings
- Offline caches for class schedules, calendar, campus announcements, department/year info, and the Android home-screen schedule widget
- Campus email folder lists, message summaries, and custom swipe gesture preferences
- Class reminder settings, selected courses for IRS background monitoring, and answered question records

**This data never leaves your device.** You can delete it anytime via **Account Center → Clear Cache** or **Clear All App Data**, or through your device's system app settings.

### 3. Device Permissions

The App requests the following permissions only when needed for the corresponding feature, and you may revoke them anytime in system settings:

| Permission | Purpose |
| :--- | :--- |
| Internet (`INTERNET`) | Connect to official KMU systems for schedules, calendar, announcements, email, IRS, and gate QR codes, as well as public weather and release info |
| Camera (`CAMERA`) | Used only when you open the QR Code Scanner for class attendance or campus links (processed locally in real time, never uploaded or saved) |
| Notifications (`POST_NOTIFICATIONS`) | Deliver local notifications when class reminders or IRS background monitoring are enabled |

## Your Control & Data Deletion

You remain in full control of your data at all times:

- **Sign Out**: Clears your active session and saved login credentials.
- **Clear Cache**: Removes locally cached schedules, announcements, email, and department/year data without resetting your preferences.
- **Clear All App Data**: Resets the App to its initial state and removes all local databases and preferences.

## Contact

If you have any questions or feedback regarding this Privacy Policy, please open an issue on the [Ikmu Plus GitHub Repository](https://github.com/potatosserver/Ikmu_Flutter).
