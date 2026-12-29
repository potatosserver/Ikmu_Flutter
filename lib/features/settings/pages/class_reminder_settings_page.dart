// 上課提醒設定頁
// 提供課前倒數提示、課前 10 分鐘上課提醒與上課中常駐顯示（整合 IRS 監控）三個獨立開關

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/class_reminder_service.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/setting_group_card.dart';

class ClassReminderSettingsPage extends ConsumerWidget {
  const ClassReminderSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final state = ref.watch(classReminderProvider);
    final notifier = ref.read(classReminderProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.classReminderTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.info_outline_rounded, color: cs.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.classReminderUnifiedHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SettingGroupCard(
            title: l10n.classReminderGroupTitle,
            children: <Widget>[
              SwitchListTile(
                secondary: Icon(Icons.hourglass_top_rounded, color: cs.primary),
                title: Text(
                  l10n.classReminderCountdownTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  l10n.classReminderCountdownDesc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                value: state.showPreClassCountdown,
                onChanged: (v) =>
                    notifier.updateSettings(showPreClassCountdown: v),
              ),
              SwitchListTile(
                secondary: Icon(Icons.alarm_rounded, color: cs.primary),
                title: Text(
                  l10n.classReminderTenMinTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  l10n.classReminderTenMinDesc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                value: state.enableTenMinAlert,
                onChanged: (v) =>
                    notifier.updateSettings(enableTenMinAlert: v),
              ),
              SwitchListTile(
                secondary: Icon(Icons.school_outlined, color: cs.primary),
                title: Text(
                  l10n.classReminderInClassTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  l10n.classReminderInClassDesc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                value: state.showInClassStatus,
                onChanged: (v) =>
                    notifier.updateSettings(showInClassStatus: v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
