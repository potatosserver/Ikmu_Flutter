# Ikmu Plus Privacy Policy

**Last Updated: December 16, 2026**

---

## Introduction

Ikmu Plus ("the App", package name `com.potatossever.ikmuplus`) is an unofficial mobile campus companion developed for students and faculty of Kaohsiung Medical University (KMU). We value your privacy and are committed to protecting any personal information involved when using the App.

This Privacy Policy explains how the App handles your data, what system permissions it uses, and the control you have over your personal information.

## How We Handle Your Data

### 1. KMU Account Credentials & Login Data

The App requires your KMU Student/Staff ID and password to query your personal class schedule, IRS instant response system, and campus services from official university systems:

- **Sent Directly to Official KMU Servers Only**: Your login credentials are transmitted solely over encrypted HTTPS connections directly to official Kaohsiung Medical University servers (`mbms.kmu.edu.tw`, `wac.kmu.edu.tw`) for authentication.
- **No Third-Party Backend Servers**: The developer does **not** send your account, password, schedule, or any academic records to any developer-hosted or third-party server.
- **Local Encrypted Storage**: When you enable "Remember Me", credentials are encrypted and stored locally on your device using system-level secure storage (Android Keystore / iOS Keychain via `flutter_secure_storage`). You can clear saved credentials anytime via **Settings → Sign Out**.

### 2. Local Cache & Preferences

The App uses `SharedPreferences` and a local cache database to store the following data **on your device only**:

- UI language preference (Traditional Chinese / English) and theme mode (Light / Dark / System)
- Offline caches for class schedule, calendar, campus venues, and campus announcements (also used by the Android home-screen schedule widget)
- Selected courses and answered question records for IRS background monitoring

**This data never leaves your device.** You can delete it anytime via **Settings → Clear Offline Cache** or through your device's system app settings.

### 3. Device Permissions

The App requests the following permissions only when needed for the corresponding feature, and you may revoke them anytime in system settings:

| Permission | Purpose |
| :--- | :--- |
| Internet (`INTERNET`) | Connect to official KMU systems for schedules, calendar, campus mail, and IRS |
| Camera (`CAMERA`) | Used only when you open the QR Code Scanner for class attendance or campus links (processed locally in real time, never uploaded or saved) |
| Notifications (`POST_NOTIFICATIONS`) | Deliver class reminders and new IRS question alerts when enabled |

## Contact

If you have any questions regarding this Privacy Policy, please open an issue on the [Ikmu Plus GitHub Repository](https://github.com/potatosserver/Ikmu_Flutter).
