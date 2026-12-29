// 語言選擇頁（搬移自 YouBike-Flutter 的 LanguageSelectionScreen 風格）

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/radio_dot.dart';

class LanguageSelectionPage extends ConsumerWidget {
  const LanguageSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.settingsLanguage),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        children: [
          RadioDot(
            label: l10n.settingsLanguageSystem,
            isSelected: currentLocale == null,
            onTap: () => ref.read(localeProvider.notifier).setLanguageCode(null),
          ),
          const SizedBox(height: 20),
          RadioDot(
            label: l10n.settingsLanguageZh,
            isSelected: currentLocale?.languageCode == 'zh',
            onTap: () => ref.read(localeProvider.notifier).setLanguageCode('zh'),
          ),
          const SizedBox(height: 20),
          RadioDot(
            label: l10n.settingsLanguageEn,
            isSelected: currentLocale?.languageCode == 'en',
            onTap: () => ref.read(localeProvider.notifier).setLanguageCode('en'),
          ),
        ],
      ),
    );
  }
}
