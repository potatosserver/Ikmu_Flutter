import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/l10n/app_localizations.dart';
import 'package:ikmu_flutter/features/mail/models/mail_models.dart';
import 'package:ikmu_flutter/features/mail/pages/mail_inbox_page.dart';
import 'package:ikmu_flutter/features/mail/providers/mail_providers.dart';

class _FakeMailNotifier extends MailNotifier {
  _FakeMailNotifier(super.ref, MailState initial) {
    state = initial;
  }

  @override
  Future<void> initialize({bool forceReload = false}) async {}
}

MailMessage _sampleMessage() {
  return MailMessage(
    uid: 101,
    sequenceId: 1,
    mailboxPath: 'INBOX',
    fromName: '教務處',
    fromAddress: 'acad@kmu.edu.tw',
    toAddresses: const <String>['student@kmu.edu.tw'],
    subject: '期末教學評量通知',
    date: DateTime(2026, 12, 29, 10, 30),
    snippet: '請於 2027/1/10 前完成教學評量',
    textBody: '請於 2027/1/10 前完成本學期教學評量問卷。',
    isRead: true,
    isBodyLoaded: true,
  );
}

Widget _wrapWithApp(MailState state) {
  return ProviderScope(
    overrides: [
      mailProvider.overrideWith((ref) => _FakeMailNotifier(ref, state)),
    ],
    child: const MaterialApp(
      locale: Locale('zh'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MailInboxPage(),
    ),
  );
}

void main() {
  testWidgets('landscape wide screen shows two-pane mail layout', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = MailState(
      messages: <MailMessage>[_sampleMessage()],
      totalCount: 1,
    );

    await tester.pumpWidget(_wrapWithApp(state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('選取對話'), findsOneWidget);
    expect(find.text('期末教學評量通知'), findsOneWidget);

    await tester.tap(find.text('期末教學評量通知'));
    await tester.pumpAndSettle();

    expect(find.text('選取對話'), findsNothing);
    expect(find.text('請於 2027/1/10 前完成本學期教學評量問卷。'), findsOneWidget);
  });

  testWidgets('portrait narrow screen stays single-pane', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = MailState(
      messages: <MailMessage>[_sampleMessage()],
      totalCount: 1,
    );

    await tester.pumpWidget(_wrapWithApp(state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('選取對話'), findsNothing);
    expect(find.text('期末教學評量通知'), findsOneWidget);
  });
}
