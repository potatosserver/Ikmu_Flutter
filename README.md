# Ikmu Plus — 高雄醫學大學行動查詢系統

> 專為高雄醫學大學（KMU）師生打造的非官方開源行動查詢 App，使用 Flutter 與 Material Design 3 設計。  
> 課表與桌面小工具 · IRS 即時答題與背景監控 · 校園信箱 · 最新消息 · 內建瀏覽器自動登入 · QR Code 掃描點名

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5+-0175C2?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://github.com/potatosserver/Ikmu_Flutter/releases)
[![Release](https://img.shields.io/github/v/release/potatosserver/Ikmu_Flutter?color=1565C0)](https://github.com/potatosserver/Ikmu_Flutter/releases)

---

## 📥 下載與測試安裝

- **GitHub Releases（直接下載 APK）**：前往 [Releases 頁面](https://github.com/potatosserver/Ikmu_Flutter/releases) 下載對應處理器架構之精簡安裝包（多數 Android 手機請選 `arm64-v8a`）。
- **Google Play 封閉測試計畫**：
  1. 加入測試群組：[Ikmu Plus Google Groups](https://groups.google.com/g/ikmu-plus)
  2. 接受測試邀請：[Google Play 測試計畫頁面](https://play.google.com/apps/testing/com.potatossever.ikmuplus)
  3. 完整圖文步驟引導請見 [`CBT_Guide.html`](CBT_Guide.html)

---

## ✨ 功能特色

### 📚 課表、提醒與桌面小工具
- **馬卡龍配色課表**：自動高亮目前上課節次、支援課程詳情檢視與 **A4 比例高解析度圖片匯出**。
- **三種尺寸 Android 桌面小工具**：提供「5 天全週」、「3 天」與「今日」三種尺寸，支援中英文自動切換與點擊直達課表。
- **整合式上課提醒**：課前倒數、課前 10 分鐘通知與上課中進度條，並於首頁「歡迎回來」卡片整合顯示目前上課中／下一堂課資訊。

### 🙋 IRS 即時答題與背景監控
- **完整即時作答**：支援快問快答、單選、多選、填空與多題連答（試卷模式），以及歷史作答紀錄查詢。
- **背景自動題目監控**：透過 Android 前景服務與排程鬧鐘於上課時段自動連線監聽 MQTT 題目推播，出題時立即通知並可一鍵直達答題畫面。
- **課程清單快取與防卡死**：支援記憶體快取秒開、12 秒逾時保護與下拉重整。

### ✉️ 高醫校園信箱（IMAP / SMTP）
- **免重新設定帳號**：自動帶入高醫信箱憑證（`u學號@kmu.edu.tw`），支援 HTML 內文閱讀、圖片附件即時預覽與多檔附件收發。
- **完整郵件管理**：支援撰寫、回覆、全部回覆、轉寄、草稿儲存、資料夾切換、搜尋篩選、滑動快捷操作與批次多選。

### 📰 最新消息、行事曆與常用網站
- **最新消息四分頁**：支援「校園公告」、「學務公告」、「教務公告」與「我的收藏」，提供關鍵字搜尋、分頁載入與完整內文閱讀。
- **仿 Android Chrome 內建瀏覽器**：支援網址列編輯、進度條、系統返回鍵聯動、電腦版網站切換與自訂書籤。
- **一鍵自動登入與 QR Code 掃描點名**：
  - 內建瀏覽器開啟**高醫校務資訊系統（WAC）**與**數位學習平台（E-Learning）**時自動登入。
  - 首頁右上角一鍵開啟 **QR Code 點名掃描器**，掃描課堂點名 QR Code 後自動開啟 WAC 並登入直達點名頁面。

### 🎨 體驗與設計
- **完整雙語支援**：繁體中文 / English 即時切換，包含課表、教師姓名中英文精準分流、桌面小工具與上課提醒。
- **Material Design 3**：高醫海洋藍主題、淺色／深色／系統主題切換，並針對平板與橫向螢幕提供自適應 `NavigationRail` 佈局。
- **雙通道更新檢查**：依發行通道自動分流使用 **Google Play In-App Update** 或 **GitHub Releases** 檢查更新。

---

## 🏗️ 專案架構概覽

```text
lib/
├── main.dart                         # App 入口與初始化
├── core/
│   ├── api/                          # KMU API Client、加密簽名、MQTT 與 WAC 課表服務
│   ├── auth/                         # 登入狀態管理與安全憑證儲存
│   ├── cache/                        # SQLite (sqflite) 與 SharedPreferences 快取層
│   ├── config/                       # 發行通道設定 (google_play / github)
│   ├── l10n/                         # ARB 多語系定義 (zh_TW / en)
│   ├── services/                     # 上課提醒、通知、背景監控與更新檢查服務
│   └── theme/                        # Material 3 主題與字體設定
├── features/
│   ├── auth/                         # 歡迎頁、自動登入畫面、登入頁
│   ├── calendar/                     # 校務行事曆
│   ├── campus_info/                  # 最新消息、常用網站、QR Code 掃描點名
│   ├── courses/                      # 我的課表、A4 匯出、成績查詢
│   ├── home/                         # 首頁整合式歡迎與上課卡片、天氣與快速入口
│   ├── irs/                          # IRS 即時答題、背景監控設定與作答紀錄
│   ├── mail/                         # 高醫 IMAP / SMTP 校園信箱
│   └── settings/                     # 設定中心、初次設定引導、權限與主題語言管理
├── routing/                          # GoRouter 路由表與守衛
└── shared/
    ├── pages/                        # 仿 Chrome 內建瀏覽器 (InAppWebViewPage)
    └── widgets/                      # AppScaffold (返回歷史導航)、設定分組卡片與更新彈窗

android/app/src/main/kotlin/com/potatossever/ikmuplus/
├── MainActivity.kt                   # 原生 MethodChannel 與通知／小工具深層連結
├── IrsMonitorForegroundService.kt    # Android 背景 IRS MQTT 監控與整合上課通知服務
├── IrsAlarmScheduler.kt              # 上課時段與課前提醒排程器
└── ScheduleWidgetRenderer.kt         # 課表桌面小工具繪製引擎 (5天 / 3天 / 當天)
```

---

## 🚀 快速開始與建置

### 環境需求
- **Flutter SDK** ≥ 3.24（Dart SDK ≥ 3.5）
- **JDK 17** 與 **Android SDK**

### 安裝依賴與本機執行
```bash
# 1. 複製專案
git clone https://github.com/potatosserver/Ikmu_Flutter.git
cd Ikmu_Flutter

# 2. 安裝依賴並產生多語系檔案
flutter pub get
flutter gen-l10n

# 3. 靜態分析
flutter analyze

# 4. 執行開發版
flutter run
```

### Release 建置指令
```bash
# 建置單一 arm64-v8a 精簡版 GitHub Release APK（含混淆與符號剝離，約 13 MB）
flutter build apk --release \
  --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/app/outputs/symbols \
  --dart-define=UPDATE_CHANNEL=github

# 建置分架構 APK（GitHub Releases 使用）
flutter build apk --release --split-per-abi \
  --obfuscate --split-debug-info=build/app/outputs/symbols \
  --dart-define=UPDATE_CHANNEL=github

# 建置 Google Play 上架用 AAB（走 Play In-App Update）
flutter build appbundle --release \
  --obfuscate --split-debug-info=build/app/outputs/symbols \
  --dart-define=UPDATE_CHANNEL=google_play
```

---

## 📦 主要依賴套件

| 套件 | 用途 |
| :--- | :--- |
| [`hooks_riverpod`](https://pub.dev/packages/hooks_riverpod) | 狀態管理與依賴注入 |
| [`go_router`](https://pub.dev/packages/go_router) | 宣告式路由與登入守衛 |
| [`dio`](https://pub.dev/packages/dio) | HTTP 網路請求 |
| [`sqflite`](https://pub.dev/packages/sqflite) / [`shared_preferences`](https://pub.dev/packages/shared_preferences) | 本地資料庫與偏好設定快取 |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | 帳密與 Token 加密儲存 |
| [`mqtt_client`](https://pub.dev/packages/mqtt_client) | IRS 即時題目 MQTT 連線 |
| [`enough_mail`](https://pub.dev/packages/enough_mail) | 高醫校園信箱 IMAP / SMTP 客戶端 |
| [`webview_flutter`](https://pub.dev/packages/webview_flutter) | 內建瀏覽器與校務系統自動登入 |
| [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) | QR Code 掃描點名（採用 Play Services Unbundled MLKit） |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | 上課提醒與 IRS 題目通知 |
| [`in_app_update`](https://pub.dev/packages/in_app_update) | Google Play 應用程式內更新 |

---

## 📋 更新紀錄與隱私權

- 更新日誌：請參閱 [`CHANGELOG.md`](CHANGELOG.md)
- 隱私權政策：請參閱 [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md)

---

## ⚠️ 免責聲明

本專案為非官方開源開發專案，與高雄醫學大學（Kaohsiung Medical University）校方無關。所有帳號憑證僅加密儲存於使用者本機裝置，並直接與高醫官方伺服器通訊，絕不經過第三方中繼伺服器。
