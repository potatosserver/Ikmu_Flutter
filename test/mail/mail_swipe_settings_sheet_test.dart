import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations_en.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations_zh.dart';
import 'package:ikmu_flutter/core/providers.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_providers.dart';
import 'package:ikmu_flutter/features/mail/widgets/mail_swipe_settings_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  _InMemorySecureStorage();

  final Map<String, String> _data = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _data[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _data.remove(key);
    } else {
      _data[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _data.remove(key);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<ProviderContainer> pumpSheet(
    WidgetTester tester, {
    required Locale locale,
  }) async {
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(_InMemorySecureStorage()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => MailSwipeSettingsSheet.show(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return container;
  }

  test('existing permanent delete/empty l10n keys remain unchanged', () {
    final zh = AppLocalizationsZh();
    final en = AppLocalizationsEn();

    expect(zh.l10nUi_363f6fc5, '永久清空');
    expect(en.l10nUi_363f6fc5, 'Empty Permanently');
    expect(zh.l10nUi_25226fcd, '永久刪除');
    expect(en.l10nUi_25226fcd, 'Delete Permanently');
    expect(zh.mailSwipeMoveToTrash, '移至垃圾桶');
    expect(en.mailSwipeMoveToTrash, 'Move to trash');
  });

  testWidgets('renders M3E radio list tiles in zh without ChoiceChip', (
    tester,
  ) async {
    final container = await pumpSheet(tester, locale: const Locale('zh'));

    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(RadioListTile<MailSwipeAction>), findsNWidgets(10));
    expect(find.text('移至垃圾桶'), findsNWidgets(2));
    expect(find.text('永久清空'), findsNothing);

    await tester.tap(find.text('切換星號').first);
    await tester.pumpAndSettle();
    expect(
      container.read(mailProvider).swipeRightAction,
      MailSwipeAction.toggleStar,
    );

    await tester.ensureVisible(find.text('無動作').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('無動作').last);
    await tester.pumpAndSettle();
    expect(
      container.read(mailProvider).swipeLeftAction,
      MailSwipeAction.none,
    );
  });

  testWidgets('renders Move to trash label in en', (tester) async {
    await pumpSheet(tester, locale: const Locale('en'));

    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(RadioListTile<MailSwipeAction>), findsNWidgets(10));
    expect(find.text('Move to trash'), findsNWidgets(2));
    expect(find.text('Empty Permanently'), findsNothing);
  });
}
