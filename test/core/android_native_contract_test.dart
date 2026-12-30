import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Android 原生 Kotlin 契約回歸檢查 (#3 / #5 / #10)', () {
    test('#5 IrsMonitorForegroundService.isEnglishLocale 與 ScheduleWidgetRenderer 共用 ikmu_schedule_widget_prefs', () {
      final rendererSrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/ScheduleWidgetRenderer.kt',
      ).readAsStringSync();
      final serviceSrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/IrsMonitorForegroundService.kt',
      ).readAsStringSync();

      expect(rendererSrc, contains('"ikmu_schedule_widget_prefs"'));
      expect(serviceSrc, contains('"ikmu_schedule_widget_prefs"'));
      expect(serviceSrc, isNot(contains('"schedule_widget_prefs"')));
    });

    test('#3 MainActivity.stopBackgroundMonitorForDisconnect 改走 rescheduleAndEvaluate 而非無條件 stopService', () {
      final mainActivitySrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/MainActivity.kt',
      ).readAsStringSync();

      final startIdx = mainActivitySrc.indexOf('"stopBackgroundMonitorForDisconnect"');
      expect(startIdx, greaterThan(-1));
      final nextHandlerIdx = mainActivitySrc.indexOf('"getDynamicSeedColor"', startIdx);
      expect(nextHandlerIdx, greaterThan(startIdx));
      final block = mainActivitySrc.substring(startIdx, nextHandlerIdx);

      expect(block, contains('IrsAlarmScheduler.rescheduleAndEvaluate(applicationContext)'));
      expect(block, isNot(contains('stopService(')));
    });

    test('#10 CourseNameFormatter.kt 與 Dart 端同步要求代碼至少包含一個數字', () {
      final kotlinSrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/CourseNameFormatter.kt',
      ).readAsStringSync();
      final dartSrc = File(
        'lib/core/utils/course_name_formatter.dart',
      ).readAsStringSync();

      const expectedPattern = r'^\s*\[(?=[A-Za-z_-]*\d)[A-Za-z0-9_-]{2,20}\]\s*';
      expect(kotlinSrc, contains(expectedPattern));
      expect(dartSrc, contains(expectedPattern));
    });

    test('WebViewDownloadBridge 與 MainActivity 完整接線下載監聽與生命週期釋放', () {
      final bridgeSrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/WebViewDownloadBridge.kt',
      ).readAsStringSync();
      final mainActivitySrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/MainActivity.kt',
      ).readAsStringSync();

      expect(bridgeSrc, contains('setDownloadListener'));
      expect(bridgeSrc, contains('Cookie'));
      expect(bridgeSrc, contains('filename\\*'));
      expect(mainActivitySrc, contains('WebViewDownloadBridge(this, flutterEngine)'));
      expect(mainActivitySrc, contains('override fun onDestroy()'));
      expect(mainActivitySrc, contains('webViewDownloadBridge?.dispose()'));
    });

    test('MainActivity.onCreate 先擷取啟動 extras 再呼叫 super.onCreate，且支援課表小工具 action 回退', () {
      final mainActivitySrc = File(
        'android/app/src/main/kotlin/com/potatossever/ikmuplus/MainActivity.kt',
      ).readAsStringSync();

      final onCreateStart = mainActivitySrc.indexOf('override fun onCreate(');
      expect(onCreateStart, greaterThan(-1));
      final extractIdx = mainActivitySrc.indexOf('extractLaunchExtras(intent)', onCreateStart);
      final superIdx = mainActivitySrc.indexOf('super.onCreate(savedInstanceState)', onCreateStart);
      expect(extractIdx, greaterThan(onCreateStart));
      expect(superIdx, greaterThan(extractIdx));

      expect(
        mainActivitySrc,
        contains('"com.potatossever.ikmuplus.OPEN_SCHEDULE_WIDGET" -> "/schedule"'),
      );
      expect(
        mainActivitySrc,
        contains('"com.potatossever.ikmuplus.OPEN_CLASS_REMINDER" -> "/schedule"'),
      );
      expect(
        mainActivitySrc,
        contains('"com.potatossever.ikmuplus.OPEN_IRS_ALERT" -> "/irs"'),
      );
    });
  });
}
