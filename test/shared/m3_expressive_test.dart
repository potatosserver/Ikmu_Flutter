import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/shared/widgets/m3_expressive.dart';

void main() {
  testWidgets('M3ConnectedButtonGroup renders inside horizontal scroll on narrow width',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: M3ConnectedButtonGroup<int>(
                items: const [
                  M3ConnectedButtonItem(value: 0, label: 'All'),
                  M3ConnectedButtonItem(value: 1, label: 'Unread'),
                  M3ConnectedButtonItem(value: 2, label: 'Starred'),
                  M3ConnectedButtonItem(value: 3, label: 'Attachments'),
                ],
                selectedValue: 0,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Attachments'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
