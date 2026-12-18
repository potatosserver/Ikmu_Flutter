// 仿 Meta 帳號管理中心頁面（整合個人資料、電子郵件、密碼安全、資料清理與登出）

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../../shared/widgets/setting_group_card.dart';
import 'storage_cache_page.dart';

class AccountCenterPage extends ConsumerWidget {
  const AccountCenterPage({
    super.key,
    required this.onResetPassword,
    required this.onClearCache,
    required this.onClearAllData,
    required this.onLogout,
  });

  final void Function(BuildContext ctx) onResetPassword;
  final void Function(BuildContext ctx) onClearCache;
  final void Function(BuildContext ctx) onClearAllData;
  final void Function(BuildContext ctx) onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final l10n = AppLocalizations.of(context);

    final authState = ref.watch(authControllerProvider);
    final profile = authState.userProfile;
    final userId = (authState.userId ?? '').trim();
    final userName = (profile?.userName.isNotEmpty == true)
        ? profile!.userName
        : (userId.isNotEmpty ? userId : (AppLocalizations.of(context).l10nAuto_4e66ec8e));
    final email = userId.isNotEmpty ? '$userId@gap.kmu.edu.tw' : '-';
    final cardColor = isDark ? cs.surfaceContainer : cs.surfaceContainerLowest;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).l10nAuto_83e113c3),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          // 頂部個人檔案 Hero 卡片
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                M3ScallopedAvatar(
                  size: 64,
                  backgroundColor: cs.primaryContainer,
                  child: Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: cs.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 帳號資訊
          FutureBuilder<String?>(
            future: () async {
              final direct = [
                if (profile?.deptName?.trim().isNotEmpty ?? false)
                  profile!.deptName!.trim(),
                if (profile?.grade?.trim().isNotEmpty ?? false)
                  AppLocalizations.of(context).l10nAuto_2590ff82(profile!.grade!.trim()),
              ].join(' · ');
              if (direct.isNotEmpty) return direct;
              if (userId.isEmpty) return null;
              final prefs = await SharedPreferences.getInstance();
              return prefs.getString('wac_dept_grade_v2_${userId.trim()}');
            }(),
            builder: (context, snap) {
              final raw = snap.data?.trim() ?? '';
              final m = raw.isEmpty
                  ? null
                  : RegExp(
                      r'^(.*?)(?:\s*[·•]\s*|\s+)((?:\d+|一|二|三|四|五|六|七)\s*年級|Year\s*\d+)$',
                      caseSensitive: false,
                    ).firstMatch(raw);
              final dept = raw.isEmpty ? '' : (m != null ? m.group(1)!.trim() : raw);
              final grade = m != null ? m.group(2)!.trim() : '';

              return SettingGroupCard(
                title: AppLocalizations.of(context).l10nAuto_74aec809,
                children: [
                  ListTile(
                    leading: Icon(Icons.badge_outlined, color: cs.onSurfaceVariant),
                    title: Text(AppLocalizations.of(context).l10nAuto_ebac29d3),
                    trailing: Text(
                      userName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.numbers_rounded, color: cs.onSurfaceVariant),
                    title: Text(AppLocalizations.of(context).l10nAuto_78c34204),
                    trailing: Text(
                      userId.isNotEmpty ? userId : '-',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (dept.isNotEmpty)
                    ListTile(
                      leading: Icon(
                        Icons.school_outlined,
                        color: cs.onSurfaceVariant,
                      ),
                      title: Text(AppLocalizations.of(context).l10nAuto_461b58cf),
                      trailing: Text(
                        dept,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (grade.isNotEmpty)
                    ListTile(
                      leading: Icon(
                        Icons.class_outlined,
                        color: cs.onSurfaceVariant,
                      ),
                      title: Text(AppLocalizations.of(context).l10nAuto_b85a02fe),
                      trailing: Text(
                        grade,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
              ListTile(
                leading: Icon(Icons.mail_outline_rounded, color: cs.onSurfaceVariant),
                title: Text(AppLocalizations.of(context).l10nAuto_d0b3084f),
                subtitle: Text(
                  userId.isNotEmpty
                      ? '${userId.toLowerCase().startsWith('u') ? userId : 'u$userId'}@kmu.edu.tw'
                      : email,
                ),
                trailing: Icon(
                  Icons.content_copy_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                onTap: () {
                  final target = userId.isNotEmpty
                      ? '${userId.toLowerCase().startsWith('u') ? userId : 'u$userId'}@kmu.edu.tw'
                      : email;
                  Clipboard.setData(ClipboardData(text: target));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppLocalizations.of(context).l10nAuto_ec94de8e(target)),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
              if (userId.isNotEmpty)
                ListTile(
                  leading: Icon(Icons.alternate_email_rounded, color: cs.onSurfaceVariant),
                  title: Text(AppLocalizations.of(context).l10nAuto_edcee96a),
                  subtitle: Text(
                    '${userId.toLowerCase().startsWith('u') ? userId : 'u$userId'}@gap.kmu.edu.tw',
                  ),
                  trailing: Icon(
                    Icons.content_copy_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () {
                    final target =
                        '${userId.toLowerCase().startsWith('u') ? userId : 'u$userId'}@gap.kmu.edu.tw';
                    Clipboard.setData(ClipboardData(text: target));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context).l10nAuto_ec94de8e(target)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
            ],
          );
            },
          ),

          // 安全性與資料
          SettingGroupCard(
            title: AppLocalizations.of(context).l10nAuto_09b3424a,
            children: [
              ListTile(
                enabled: userId.isNotEmpty,
                leading: Icon(Icons.lock_reset_rounded, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsResetPassword),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: userId.isNotEmpty ? () => onResetPassword(context) : null,
              ),
              ListTile(
                leading: Icon(Icons.cleaning_services_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsClearCache),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StorageCachePage(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.delete_forever_outlined, color: cs.error),
                title: Text(
                  l10n.settingsClearAllData,
                  style: TextStyle(color: cs.error),
                ),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.error),
                onTap: () => onClearAllData(context),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 底部全寬膠囊登出按鈕
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.tonalIcon(
              onPressed: () => onLogout(context),
              style: FilledButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.onErrorContainer,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                l10n.settingsLogout,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: cs.onErrorContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
