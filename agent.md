# Ikmu Plus — Agent 開發與發佈指南

本文件彙整 **Ikmu Plus**（`com.potatossever.ikmuplus`）的開發規範、本機編譯指令、Git／GitHub Actions 發佈流程、體積控制與關鍵防踩雷守則。

---

## 1. 專案定位與基本資訊

- **App 名稱 / 套件 ID**：Ikmu Plus / `com.potatossever.ikmuplus`
- **GitHub 儲存庫**：`https://github.com/potatosserver/Ikmu_Flutter`
- **Firebase 專案**：`ikmu-plus`（Android App ID: `1:617795716078:android:1b1073364d04ebf99384ff`）
- **目標平台**：**專攻 Android（含 GMS）**，不再維護 iOS、Web 與桌面版。
- **已移除且不再維護的功能**：場地查詢（`classroom`）、舊版 API 成績頁（`my_scores_page`）、交通資訊（`traffic_page`），切勿重新引入相關頁面、API 或文案。現行成績查詢頁為 WAC 原生實作 [wac_grades_page.dart](lib/features/courses/pages/wac_grades_page.dart)（`/grades`），須持續維護。
- **溝通語言**：一律使用**繁體中文（zh-TW）**回覆。

---

## 2. 本機環境與編譯規範

- **Flutter SDK 路徑**：`/home/user/flutter/flutter/bin/flutter`
- **本機編譯前必先拉取遠端最新進度（防止版本號落後）**：
  `release-workflow.yml` 每次發佈都會在遠端自動升版 `pubspec.yaml`，因此本機編譯測試 APK／AAB 前務必先執行：
  ```bash
  git pull --rebase origin main
  ```
- **修改程式碼後必做靜態分析**：
  ```bash
  /home/user/flutter/flutter/bin/flutter analyze --no-fatal-infos
  ```
- **修改多語系（`.arb`）後必做**：
  ```bash
  /home/user/flutter/flutter/bin/flutter gen-l10n
  ```
- **本機測試 APK 編譯（一律只編 `arm64-v8a`）**：
  ```bash
  /home/user/flutter/flutter/bin/flutter build apk --release \
    --target-platform android-arm64 \
    --obfuscate --split-debug-info=build/app/outputs/symbols \
    --dart-define=UPDATE_CHANNEL=github
  ```
- **複製測試檔至桌面（使用時間戳檔名避免手機端下載快取）**：
  ```bash
  cp build/app/outputs/flutter-apk/app-release.apk "/home/user/桌面/IkmuPlus_$(date +%m%d_%H%M).apk"
  ```
- **本機編譯 Google Play AAB（僅在需要本機驗證時使用）**：
  ```bash
  /home/user/flutter/flutter/bin/flutter build appbundle --release \
    --obfuscate --split-debug-info=build/app/outputs/symbols \
    --dart-define=UPDATE_CHANNEL=google_play
  ```
  > 註：本機若未安裝 `cmdline-tools/apkanalyzer`，Flutter 結尾 strip 檢查會誤報失敗；實際上 Gradle 已成功產出 `build/app/outputs/bundle/release/app-release.aab`，可用 `unzip -l` 確認 `BUNDLE-METADATA/com.android.tools.build.debugsymbols/*.so.sym` 與 `jarsigner -verify` 確認簽章。正式上架優先以 GitHub Actions 產出為準。

---

## 3. Git 推送與 GitHub Actions 發佈流程

> **原則**：未經使用者明確要求，**不要主動 `git push` 或觸發 GitHub Actions Workflow**。

### 標準發佈步驟
1. **同步遠端進度**：`release-workflow.yml` 每次發佈會自動產生 `chore(release): Release vX.Y.Z` 升版 commit，推送前務必先同步：
   ```bash
   git fetch origin
   git log origin/main -n 3 --oneline
   ```
   若本機 `HEAD` 落後於 bot 的升版 commit，先對齊 `origin/main`（確保 `pubspec.yaml` 版本號與遠端一致，讓下次 Action 自動 `+1` 遞增 `versionCode`）。
2. **更新 `CHANGELOG.md`**：在檔案最上方新增對應版本的更新條目（例如 `## 1.2.6 - YYYY-MM-DD`），`release-workflow.yml` 偵測到已存在該版本標題就會直接沿用，不會覆蓋成預設文字。
3. **機密檔案檢查**：`git status --short` 確認**絕對不包含**：
   - `android/key.properties`
   - `*.jks`
   - `android/app/google-services.json`
4. **提交並推送至 `main`**：
   ```bash
   git add <files>
   git commit -m "<conventional commit message>"
   git push origin main
   ```
5. **觸發正式發佈 Workflow**：
   ```bash
   gh workflow run release-workflow.yml -f version=vX.Y.Z
   gh run list --workflow=release-workflow.yml --limit 2
   ```
   - Workflow 會自動從 GitHub Secrets 還原 `KEYSTORE_BASE64` 與 `GOOGLE_SERVICES_JSON_BASE64`，升版 `pubspec.yaml`，同時產出 **Google Play AAB（`UPDATE_CHANNEL=google_play`）** 與 **分架構 GitHub APK（`UPDATE_CHANNEL=github`）** 並發佈 Release。

---

## 4. 安裝包體積控制守則（維持 ~13 MB 級距）

- **禁止引入重型依賴**：
  - 不可重新加入 `cloud_firestore`（會帶入 ~2 MB 的 gRPC / Protobuf / Guava）、`firebase-analytics`、`flutter_widget_from_html_core`、`fl_chart`、`cupertino_icons`、`equatable`、`sqflite_common_ffi`。
  - Firestore 寫入一律透過現有 `dio` 呼叫 **Firestore REST `:commit` API**（[firestore_device_stats_service.dart](lib/core/services/firebase/firestore_device_stats_service.dart)），自動帶入 `X-Firebase-AppCheck` header 與 `setToServerValue: "REQUEST_TIME"`。
- **Gradle 與資源壓縮設定**（[android/app/build.gradle.kts](android/app/build.gradle.kts)）：
  - 維持 `isMinifyEnabled = true`、`isShrinkResources = true`、`useLegacyPackaging = true`。
  - 維持 `androidResources { localeFilters += listOf("zh", "zh-rTW", "en") }` 過濾多餘語系。
  - 維持 `packaging.resources.excludes` 排除 `google/**/*.proto`、`META-INF/*.kotlin_module`、`**/*.kotlin_builtins`、`DebugProbesKt.bin`。
  - 啟動圖示使用 WebP，且 `pubspec.yaml` 不將僅供編譯期使用的 `assets/icons/` 打包進 `flutter_assets`。

---

## 5. 關鍵架構與防踩雷守則

### UI 與設計
- 遵循 **Material 3 Expressive Tonal** 風格（[app_theme.dart](lib/core/theme/app_theme.dart)）：無框 `20px` 圓角 Tonal 卡片、零陰影扁平化 AppBar。
- **導覽架構**：已移除底部導覽列；由首頁快速入口透過 GoRouter `push` 進入各功能頁，各子頁統一使用 [app_back_button.dart](lib/shared/widgets/app_back_button.dart)（`AppBackButton`，可 `pop` 時返回上一頁，冷啟動或深層連結無法 `pop` 時自動導回首頁），[app_scaffold.dart](lib/shared/widgets/app_scaffold.dart) 僅負責啟動自動更新檢查。

### Firebase 與隱私安全
- 登入高醫 `/verify` API 時 `fcmToken` 一律傳 `null`（`ikmu-plus` 產生的 FCM token 僅寫入自己的 Firestore `device_stats`，絕不傳給學校伺服器）。
- 修改 `firestore.rules` 時必須維持 `allow read: if false;`、`data.last_active == request.time` 與嚴格的 `deviceId`／欄位白名單驗證。

### Android 原生前景服務與通知（[IrsMonitorForegroundService.kt](android/app/src/main/kotlin/com/potatossever/ikmuplus/IrsMonitorForegroundService.kt)、[IrsAlarmScheduler.kt](android/app/src/main/kotlin/com/potatossever/ikmuplus/IrsAlarmScheduler.kt)）
- **防 Samsung One UI / Android 13–15 閃退**：維持 `START_NOT_STICKY`、`intent == null` 防護、Android 15 `onTimeout()`、`startForeground` / `notify` / `IrsAlarmReceiver` 的 `try/catch` 防護。
- **整分 `:00` 秒倒數對齊**：透過動態註冊 `Intent.ACTION_TIME_TICK` 搭配 `millisUntilNextMinuteBoundary()` 對齊系統時鐘整分跳動。
- **穿戴裝置（小米手環）通知相容**：
  - 常駐倒數／服務通知必須設 `setLocalOnly(true)`、`setOngoing(true)`、`setOnlyAlertOnce(true)` 與獨立群組 `ikmu_ongoing_service`，不干擾手環監聽器。
  - 課前 10 分鐘提醒與 IRS 新題目通知必須設 `setLocalOnly(false)`、`VISIBILITY_PUBLIC`、`BigTextStyle`、`CATEGORY_REMINDER`／`CATEGORY_MESSAGE`，且**不要加上無摘要的 `setGroup`**（避免 MIUI／HyperOS 隱藏單則通知）。

### 內建瀏覽器、QR 掃描與校園信箱
- **內建瀏覽器**（[in_app_webview_page.dart](lib/shared/pages/in_app_webview_page.dart)）：仿 Chrome Omnibar、支援 WAC／E-Learning 自動登入（學號不加 `u` 前綴），並內建防 WAC 中繼轉址返回循環機制（偵測彈回時以 `window.history.go(-2)` 跨過中繼頁）。
- **QR 掃描點名**（[qr_scanner_page.dart](lib/features/campus_info/pages/qr_scanner_page.dart)）：使用 `mobile_scanner 7.x`，開啟 `autoZoom: true`、`1920×1080`、`DetectionSpeed.unrestricted`、雙指縮放、`1x/2x/3x` 快捷鈕與相簿選圖掃描。
- **校園信箱**（[mail_detail_page.dart](lib/features/mail/pages/mail_detail_page.dart)、[kmu_mail_service.dart](lib/features/mail/services/kmu_mail_service.dart)）：
  - HTML 信件採單一滾動整合式 `_MailUnifiedWebView`（避免雙滾動軸與 Android GPU 4096px 紋理黑框）。
  - Big5／CP950 與 RFC 2045 Quoted-Printable 透過 `MainActivity.kt` 原生 `decodeCharset` 解碼。
  - 支援垃圾桶還原至收件匣、立即清空垃圾桶、Gmail 風格多選與自訂左右滑動手勢。
