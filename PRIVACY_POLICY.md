# Ikmu Plus 隱私權政策 / Privacy Policy

**最後更新日期 / Last Updated：2026 年 12 月 1 日 (December 1, 2026)**

---

## 簡介

Ikmu Plus（以下稱「本應用程式」，套件名稱 `com.potatossever.ikmuplus`）是一款專為高雄醫學大學（Kaohsiung Medical University, KMU）師生開發的非官方行動校園查詢工具。我們高度重視您的隱私，並致力於保護您在使用本應用程式過程中可能涉及的任何個人資料。

本隱私權政策說明本應用程式如何處理您的資料、使用哪些系統權限，以及您對個人資料所擁有的控制權。

## 我們如何處理您的資料

### 1. 高醫帳號憑證與登入資料

本應用程式需要您輸入高雄醫學大學學號／員工編號與密碼，以向校方系統查詢您的個人課表、IRS 即時答題與校務資訊：

- **僅直接傳送至校方官方伺服器**：您的登入憑證僅會透過加密連線（HTTPS）直接傳送至高雄醫學大學官方伺服器（`mbms.kmu.edu.tw`、`wac.kmu.edu.tw`）進行身分驗證。
- **無第三方後端伺服器**：開發者**不會**將您的帳號、密碼、課表或任何學籍資料傳送至開發者自建伺服器或任何第三方伺服器。
- **本機加密儲存**：當您勾選「記住我」時，登入憑證僅透過系統級安全儲存機制（Android Keystore / iOS Keychain via `flutter_secure_storage`）加密保存於您的裝置本機。您可以隨時透過「設定 → 登出」清除保存的憑證。

### 2. 本機快取與偏好設定

本應用程式使用 `SharedPreferences` 與本機快取資料庫，僅在**您的裝置上**儲存以下資料：

- 介面語言設定（繁體中文／English）與主題模式（淺色／深色／跟隨系統）
- 課表、行事曆、場地與校園公告離線快取（同時供 Android 桌面課表小工具顯示）
- IRS 背景自動題目監控的課程勾選偏好與已作答題目紀錄

**這些資料完全不會離開您的裝置。** 您可以隨時在「設定 → 清除離線快取」或透過系統設定清除應用程式資料予以刪除。

### 3. 裝置權限用途

本應用程式僅於對應功能需要時向您請求以下權限，您可隨時於系統設定中撤銷：

| 權限 | 用途說明 |
| :--- | :--- |
| 網際網路 (`INTERNET`) | 連線至高雄醫學大學校方系統查詢課表、行事曆、場地、校內信箱與 IRS 即時答題 |
| 相機 (`CAMERA`) | 僅在您主動開啟「QR Code 掃描」功能時，用於掃描課堂點名與校園連結 QR Code（影像僅於本機即時辨識，不上傳或儲存） |
| 通知 (`POST_NOTIFICATIONS`) | 在背景監控到老師發布 IRS 新題目或即將上課時發送提醒通知 |
| 前景服務／精準鬧鐘／開機啟動 | 僅在您主動開啟「IRS 背景自動偵測」時，於上課時段穩定維持題目監控 |
| 略過電池最佳化（選用） | 協助避免系統在休眠時中斷您主動開啟的 IRS 背景監控 |
| 儲存／媒體庫寫入（選用） | 僅在您點擊「匯出課表圖片」時，將產生的 A4 課表 PNG 儲存至相簿 |

## 我們不蒐集的資料

本應用程式**不會**蒐集、出售或與第三方分享以下任何資料：

- 廣告識別碼（Advertising ID）、IMEI 或跨 App 追蹤識別碼
- 位置資訊（GPS 定位）
- 聯絡人、通話紀錄、簡訊或與匯出課表無關的相簿內容
- 使用行為分析、廣告 SDK 或第三方遙測追蹤資料

## 第三方連線服務

本應用程式僅為提供校園功能而連線至以下服務：

| 服務 | 用途 | 傳送內容 |
| :--- | :--- | :--- |
| 高雄醫學大學校方系統（`mbms.kmu.edu.tw`、`wac.kmu.edu.tw`、`wm.kmu.edu.tw`） | 登入驗證、課表、行事曆、場地、數位學習與 IRS 即時答題 | 使用者主動輸入之登入憑證與答題內容 |
| 高雄醫學大學校內信箱伺服器（`imap.kmu.edu.tw`、`smtp.kmu.edu.tw`） | 透過加密連線（IMAP/SMTP TLS）收發校內電子郵件 | 使用者主動輸入之信箱帳號密碼與郵件內容 |
| 公開天氣資訊 API（`api.open-meteo.com`） | 首頁顯示高雄校區即時天氣 | 固定校區座標（不含任何個人或裝置資訊） |
| GitHub Releases API（`api.github.com`） | 僅於 GitHub 發行版檢查應用程式是否有新版本 | 唯讀版本查詢請求（不含任何個人或帳號資料） |

本應用程式未整合任何第三方廣告網路、分析或追蹤 SDK。

## 兒童隱私

本應用程式係面向大專院校師生設計之校園工具，不會有意蒐集 13 歲以下兒童的個人資訊。

## 資料保留與刪除

所有本機儲存之快取、偏好設定與加密憑證僅保留於您的裝置端。您可以隨時透過以下方式永久刪除所有資料：

1. 在應用程式內前往「設定 → 登出」以清除登入憑證；
2. 在應用程式內前往「設定 → 清除快取」以刪除所有離線課表與快取資料；
3. 解除安裝本應用程式，系統將永久移除所有本機資料。

## 政策變更

我們可能會配合功能更新或法規需求修訂本隱私權政策，更新後將發布於此頁面並註明「最後更新日期」。

## 聯絡我們

如果您對本隱私權政策或資料保護有任何疑問，歡迎透過 GitHub 儲存庫提交 Issue 聯繫開發者：

- GitHub：[https://github.com/potatosserver/Ikmu_Flutter](https://github.com/potatosserver/Ikmu_Flutter)

---

## English Summary

**Ikmu Plus** (`com.potatossever.ikmuplus`) is an unofficial campus companion app for Kaohsiung Medical University (KMU) students and faculty.

- **No Developer Backend / No Data Collection**: Your KMU credentials are sent directly via HTTPS only to official KMU servers (`mbms.kmu.edu.tw`, `wac.kmu.edu.tw`) for authentication and academic queries. The developer does not operate any intermediate backend server and does not collect, store, or share personal data with third parties.
- **Local-Only Storage**: Optional "Remember me" credentials are encrypted locally using platform secure storage (Android Keystore / iOS Keychain via `flutter_secure_storage`). Schedule caches, widget data, and language/theme preferences remain strictly on your device.
- **No Ads or Analytics**: The app contains no third-party advertising, analytics, or tracking SDKs.
- **Permissions**: Notifications and optional background alarms/battery optimization exemption are used solely for user-enabled IRS live quiz alerts and class reminders. Media gallery write access is used solely when the user exports their schedule as a PNG image.
- **Data Deletion**: Signing out, clearing cache in Settings, or uninstalling the app permanently removes all locally stored data.
- **Contact**: Please open an issue at [https://github.com/potatosserver/Ikmu_Flutter](https://github.com/potatosserver/Ikmu_Flutter).
