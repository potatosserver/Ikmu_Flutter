// 設定頁面（搬移自 YouBike-Flutter 的 SettingGroupCard 簡約 Material 3 風格，並支援完整 i18n）

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/setting_group_card.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../../irs/services/irs_background_monitor_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String _versionText =
      '${AppConstants.appName} v${AppConstants.version} (Build ${AppConstants.buildNumber})';
  int? _cachedEntriesCount;
  bool _isClearingCache = false;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
    _loadCacheStats();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _versionText =
            '${AppConstants.appName} v${info.version} (Build ${info.buildNumber})';
      });
    } catch (_) {}
  }

  static const List<CacheBoxes> _clearableBoxes = <CacheBoxes>[
    CacheBoxes.calendar,
    CacheBoxes.classroom,
    CacheBoxes.courses,
    CacheBoxes.campusInfo,
    CacheBoxes.generic,
  ];

  Future<void> _loadCacheStats() async {
    try {
      final cache = ref.read(cacheServiceProvider);
      var total = 0;
      for (final box in _clearableBoxes) {
        total += await cache.length(box);
      }
      if (!mounted) return;
      setState(() => _cachedEntriesCount = total);
    } catch (_) {}
  }

  String _themeLabel(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.system:
        return l10n.settingsThemeSystem;
      case ThemeMode.light:
        return l10n.settingsThemeLight;
      case ThemeMode.dark:
        return l10n.settingsThemeDark;
    }
  }

  String _localeLabel(Locale? locale, AppLocalizations l10n) {
    if (locale == null) return l10n.settingsLanguageSystem;
    if (locale.languageCode == 'en') return l10n.settingsLanguageEn;
    return l10n.settingsLanguageZh;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final appLocale = ref.watch(localeProvider);
    final authState = ref.watch(authControllerProvider);
    final irsSmartRecommend = ref.watch(irsSmartRecommendProvider);
    final bgState = ref.watch(irsBackgroundMonitorProvider);
    final profile = authState.userProfile;
    final hasUserId = authState.userId != null && authState.userId!.isNotEmpty;

    final bgSubtitle = bgState.enabled
        ? (bgState.watchedCourses.isEmpty
            ? l10n.settingsIrsBgDetectEmpty
            : l10n.settingsIrsBgDetectCount(bgState.watchedCourses.length))
        : l10n.settingsIrsBgDetectOff;

    final cacheSubtitle = _cachedEntriesCount == null
        ? l10n.settingsClearCacheCalculating
        : (_cachedEntriesCount == 0
            ? l10n.settingsClearCacheEmpty
            : l10n.settingsClearCacheCount(_cachedEntriesCount!));

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          children: [
            // ── 外觀與語言 ──
            SettingGroupCard(
              title: l10n.settingsGroupAppearance,
              children: [
                _buildItem(
                  icon: Icons.palette_outlined,
                  title: l10n.settingsTheme,
                  subtitle: _themeLabel(themeMode, l10n),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => context.push(RoutePaths.settingsTheme),
                ),
                _buildItem(
                  icon: Icons.language_outlined,
                  title: l10n.settingsLanguage,
                  subtitle: _localeLabel(appLocale, l10n),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => context.push(RoutePaths.settingsLanguage),
                ),
              ],
            ),

            // ── IRS 與通知 ──
            SettingGroupCard(
              title: l10n.settingsGroupIrs,
              children: [
                _buildItem(
                  icon: Icons.auto_awesome_outlined,
                  title: l10n.settingsIrsSmartRecommend,
                  subtitle: l10n.settingsIrsSmartRecommendDesc,
                  trailing: Switch(
                    value: irsSmartRecommend,
                    onChanged: (value) {
                      ref
                          .read(irsSmartRecommendProvider.notifier)
                          .setEnabled(value);
                    },
                    activeTrackColor: cs.primary,
                    activeThumbColor: cs.onPrimary,
                  ),
                ),
                _buildItem(
                  icon: Icons.notifications_active_outlined,
                  title: l10n.settingsIrsBgDetect,
                  subtitle: bgSubtitle,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => context.push(RoutePaths.irsAutoDetect),
                ),
                _buildItem(
                  icon: Icons.shield_outlined,
                  title: l10n.settingsPermissions,
                  subtitle: l10n.settingsPermissionsDesc,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => context.push(RoutePaths.permissions),
                ),
              ],
            ),

            // ── 帳號 ──
            SettingGroupCard(
              title: l10n.settingsGroupAccount,
              children: [
                _buildItem(
                  icon: Icons.person_outline_rounded,
                  title: l10n.settingsProfile,
                  subtitle: hasUserId
                      ? '${profile?.userName.isNotEmpty == true ? profile!.userName : authState.userId}（${authState.userId}）'
                      : '-',
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => _showProfileDialog(context, authState, l10n),
                ),
                _buildItem(
                  icon: Icons.lock_reset_rounded,
                  title: l10n.settingsResetPassword,
                  subtitle: l10n.settingsResetPasswordDesc,
                  enabled: hasUserId,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: !hasUserId
                      ? null
                      : () => _showResetPasswordDialog(
                            context,
                            authState.userId ?? '',
                            l10n,
                          ),
                ),
                _buildItem(
                  icon: Icons.logout_rounded,
                  title: l10n.settingsLogout,
                  iconColor: cs.error,
                  titleColor: cs.error,
                  onTap: () => _showLogoutDialog(context, l10n),
                ),
              ],
            ),

            // ── 資料與儲存 ──
            SettingGroupCard(
              title: l10n.settingsGroupStorage,
              children: [
                _buildItem(
                  icon: Icons.cleaning_services_outlined,
                  title: l10n.settingsClearCache,
                  subtitle: cacheSubtitle,
                  trailing: _isClearingCache
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: cs.onSurfaceVariant,
                        ),
                  onTap: _isClearingCache
                      ? null
                      : () => _showClearCacheDialog(context, l10n),
                ),
              ],
            ),

            // ── 關於 ──
            SettingGroupCard(
              title: l10n.settingsGroupAbout,
              children: [
                _buildItem(
                  icon: Icons.info_outline_rounded,
                  title: l10n.settingsVersion,
                  subtitle: _versionText,
                ),
                _buildItem(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.settingsPrivacy,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => _showInfoDialog(
                    context,
                    l10n: l10n,
                    title: l10n.settingsPrivacy,
                    content:
                        '本應用程式（i高醫）僅於裝置端儲存您的登入工作階段、課表與公開校園資訊快取，用於提升載入速度與離線瀏覽體驗。\n\n'
                        '所有帳密驗證與校務資料均直接與高雄醫學大學官方伺服器加密通訊，不會將您的個人資料傳送至任何第三方伺服器。您隨時可透過「清除快取」或「登出」移除本機資料。',
                  ),
                ),
                _buildItem(
                  icon: Icons.description_outlined,
                  title: l10n.settingsTerms,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: cs.onSurfaceVariant,
                  ),
                  onTap: () => _showInfoDialog(
                    context,
                    l10n: l10n,
                    title: l10n.settingsTerms,
                    content:
                        '本應用程式提供高雄醫學大學師生查詢課表、行事曆、場地、校園資訊與參與 IRS 即時答題使用。\n\n'
                        '課表、行事曆與 IRS 題目資料皆以校方伺服器最新公告為準；使用本系統時請妥善保管個人帳號與密碼，並遵守校方資訊安全規範。',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// YouBike-Flutter 風格設定列表項
  Widget _buildItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
    Color? titleColor,
    Color? subtitleColor,
    bool enabled = true,
  }) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      enabled: enabled,
      leading: Icon(
        icon,
        color: iconColor ?? cs.onSurfaceVariant,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: enabled ? (titleColor ?? cs.onSurface) : cs.onSurface.withValues(alpha: 0.38),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: subtitleColor ?? cs.onSurfaceVariant,
              ),
            )
          : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _showProfileDialog(
    BuildContext context,
    AuthState authState,
    AppLocalizations l10n,
  ) {
    final profile = authState.userProfile;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsProfile),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(
              label: l10n.profileNameLabel,
              value: profile?.userName.isNotEmpty == true
                  ? profile!.userName
                  : '-',
            ),
            const SizedBox(height: 10),
            _InfoRow(
              label: l10n.profileIdLabel,
              value: authState.userId ?? '-',
            ),
            const SizedBox(height: 10),
            _InfoRow(
              label: l10n.profileRoleLabel,
              value: profile?.userType.isNotEmpty == true
                  ? (profile!.userType == '學生'
                      ? l10n.profileStudentRole
                      : profile.userType)
                  : l10n.profileStudentRole,
            ),
          ],
        ),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  void _showResetPasswordDialog(
    BuildContext context,
    String userId,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    var isSubmitting = false;
    var isSuccess = false;
    String? errorMessage;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          icon: Icon(
            isSuccess ? Icons.mark_email_read_outlined : Icons.lock_reset_rounded,
            size: 32,
            color: isSuccess ? colorScheme.tertiary : colorScheme.primary,
          ),
          title: Text(
            isSuccess ? l10n.resetPwSentTitle : l10n.resetPwConfirmTitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isSuccess)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.resetPwSentHeadline,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.resetPwSentBody,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Text(
                  l10n.resetPwConfirmHeadline(userId),
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.resetPwConfirmBody,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      errorMessage!,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
          actions: [
            if (isSuccess)
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.commonDone),
              )
            else ...[
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() {
                          isSubmitting = true;
                          errorMessage = null;
                        });
                        final res = await ref
                            .read(endpointsProvider)
                            .auth
                            .requestPasswordReset(esno: userId);
                        if (!ctx.mounted) return;
                        setDialogState(() {
                          isSubmitting = false;
                          if (res.success) {
                            isSuccess = true;
                          } else {
                            errorMessage = res.message;
                          }
                        });
                      },
                child: isSubmitting
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : Text(l10n.resetPwConfirmAction),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsLogoutConfirmTitle),
        content: Text(l10n.settingsLogoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authControllerProvider.notifier).logout();
            },
            child: Text(l10n.settingsLogout),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsClearCacheConfirmTitle),
        content: Text(l10n.settingsClearCacheConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _performClearCache(l10n);
            },
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
  }

  Future<void> _performClearCache(AppLocalizations l10n) async {
    setState(() => _isClearingCache = true);
    try {
      final cache = ref.read(cacheServiceProvider);
      await Future.wait(_clearableBoxes.map(cache.clear));
      ref.invalidate(scheduleProvider);
      await _loadCacheStats();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsClearCacheDone)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isClearingCache = false);
    }
  }

  void _showInfoDialog(
    BuildContext context, {
    required AppLocalizations l10n,
    required String title,
    required String content,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(
            content,
            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(height: 1.55),
          ),
        ),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
