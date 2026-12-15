// 功能、提醒與權限設定子頁面（從設定主頁收攏的進階開關與通知權限）

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/setting_group_card.dart';

class FeaturesSettingsPage extends ConsumerWidget {
  const FeaturesSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final irsSmartRecommend = ref.watch(irsSmartRecommendProvider);
    final examSuiteEnabled = ref.watch(examSuiteEnabledProvider);
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEn ? 'Features, Reminders & Permissions' : '功能、提醒與權限',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          SettingGroupCard(
            title: isEn ? 'Smart Features' : '智慧與輔助功能',
            children: [
              ListTile(
                leading: Icon(
                  Icons.auto_awesome_outlined,
                  color: cs.onSurfaceVariant,
                ),
                title: Text(
                  isEn ? 'Smart Course Recommendation' : '依課表智慧推薦課程',
                ),
                trailing: Switch(
                  value: irsSmartRecommend,
                  onChanged: (value) {
                    ref
                        .read(irsSmartRecommendProvider.notifier)
                        .setEnabled(value);
                  },
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.extension_outlined,
                  color: cs.onSurfaceVariant,
                ),
                title: Text(
                  isEn ? 'Exam Suite' : 'Exam Suite 輔助套件',
                ),
                subtitle: Text(
                  isEn
                      ? 'Inject Exam Suite panel on E-Learning'
                      : '於 E-Learning 注入 Exam Suite 面板',
                ),
                trailing: Switch(
                  value: examSuiteEnabled,
                  onChanged: (value) {
                    ref
                        .read(examSuiteEnabledProvider.notifier)
                        .setEnabled(value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SettingGroupCard(
            title: l10n.settingsGroupRemindersAndPerms,
            children: [
              ListTile(
                leading: Icon(Icons.alarm_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsClassReminders),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => context.push(RoutePaths.settingsClassReminders),
              ),
              ListTile(
                leading: Icon(Icons.notifications_active_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsIrsBgDetect),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => context.push(RoutePaths.irsAutoDetect),
              ),
              ListTile(
                leading: Icon(Icons.shield_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsPermissions),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => context.push(RoutePaths.permissions),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
