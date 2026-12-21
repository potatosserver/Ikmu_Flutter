// 設定頁面（搬移自 YouBike-Flutter 的 SettingGroupCard 簡約 Material 3 風格，並支援完整 i18n）

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
import '../../../core/config/app_environment.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/class_reminder_service.dart';
import '../../../core/services/update_checker_service.dart';
import '../../../shared/widgets/github_update_alert_dialog.dart';
import '../../../shared/widgets/google_play_icon.dart';
import '../../../shared/widgets/setting_group_card.dart';
import 'about_page.dart';
import 'appearance_settings_page.dart';
import 'language_selection_page.dart';
import 'account_center_page.dart';
import 'features_settings_page.dart';
import '../../courses/pages/my_schedule_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String _versionOnly = AppConstants.version;
  String _versionShort = 'v${AppConstants.version}';
  String _versionText =
      '${AppConstants.appName} v${AppConstants.version} (Build ${AppConstants.buildNumber})';
  int? _cachedEntriesCount;
  bool _isClearingCache = false;
  bool _isResettingApp = false;
  bool _isCheckingUpdate = false;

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
        _versionOnly = info.version.split('+').first;
        _versionShort = 'v${info.version}';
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
        return l10n.settingsLanguageSystem;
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
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.navSettings),
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          children: [
            // ── 參數設定 ──
            SettingGroupCard(
              title: l10n.settingsGroupGeneral,
              children: [
                _buildItem(
                  icon: Icons.palette_outlined,
                  title: l10n.settingsTheme,
                  trailing: _buildValueChevron(_themeLabel(themeMode, l10n)),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AppearanceSettingsPage(),
                    ),
                  ),
                ),
                _buildItem(
                  icon: Icons.language_outlined,
                  title: l10n.settingsLanguage,
                  trailing: _buildValueChevron(_localeLabel(appLocale, l10n)),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LanguageSelectionPage(),
                    ),
                  ),
                ),
                _buildItem(
                  icon: Icons.tune_rounded,
                  title: AppLocalizations.of(context).l10nAuto_75bb0ced,
                  subtitle: AppLocalizations.of(context).l10nAuto_b64ca73b,
                  trailing: _buildValueChevron(null),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FeaturesSettingsPage(),
                    ),
                  ),
                ),
              ],
            ),

            // ── 帳號管理中心（仿 Meta 帳號管理中心） ──
            SettingGroupCard(
              title: l10n.settingsGroupAccount,
              children: [
                _buildItem(
                  icon: Icons.manage_accounts_outlined,
                  title: AppLocalizations.of(context).l10nAuto_83e113c3,
                  subtitle: AppLocalizations.of(context).l10nAuto_824b481f,
                  trailing: _buildValueChevron(null),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AccountCenterPage(
                        onResetPassword: (ctx) => _showResetPasswordDialog(
                          ctx,
                          authState.userId ?? '',
                          l10n,
                        ),
                        onClearCache: (ctx) => _showClearCacheDialog(ctx, l10n),
                        onClearAllData: (ctx) => _showClearAllDataDialog(ctx, l10n),
                        onLogout: (ctx) => _showLogoutDialog(ctx, l10n),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── 關於 ──
            SettingGroupCard(
              title: l10n.settingsGroupAbout,
              children: [
                _buildItem(
                  icon: Icons.info_outline_rounded,
                  title: l10n.settingsAboutApp,
                  trailing: _buildValueChevron(_versionShort),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutPage(),
                    ),
                  ),
                ),
                if (!AppEnvironment.isWeb)
                  _buildItem(
                    icon: Icons.system_update_outlined,
                    title: l10n.settingsCheckUpdates,
                    trailing: _isCheckingUpdate
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : _buildValueChevron(null),
                    onTap: _isCheckingUpdate
                        ? null
                        : () => _checkForUpdates(l10n),
                  ),
                if (AppEnvironment.isGooglePlay || AppEnvironment.isWeb)
                  ListTile(
                    leading: GooglePlayIcon(
                      size: 22,
                      color: cs.onSurfaceVariant,
                    ),
                    title: Text(
                      l10n.settingsOpenGooglePlay,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurface,
                      ),
                    ),
                    trailing: Icon(
                      Icons.open_in_new_rounded,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    ),
                    onTap: () => UpdateCheckerService().openGooglePlayStore(),
                  ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildValueChevron(String? value) {
    final cs = Theme.of(context).colorScheme;
    if (value == null || value.isEmpty) {
      return Icon(
        Icons.chevron_right_rounded,
        size: 22,
        color: cs.onSurfaceVariant,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 132),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.chevron_right_rounded,
          size: 22,
          color: cs.onSurfaceVariant,
        ),
      ],
    );
  }

  void _showAboutDialog(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsAboutApp),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.appSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: cs.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _versionText,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.storefront_outlined,
                    size: 18, color: cs.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Channel: ${AppEnvironment.displayChannel}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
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

  Future<void> _checkForUpdates(AppLocalizations l10n) async {
    setState(() => _isCheckingUpdate = true);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.updateChecking),
        duration: const Duration(seconds: 2),
      ),
    );

    final service = UpdateCheckerService();
    try {
      final result = await service.checkForUpdate(
        currentVersion: _versionOnly,
      );
      if (!mounted) return;
      messenger.hideCurrentSnackBar();

      if (result.hasError) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.updateCheckFailed}: ${result.errorMessage ?? ''}',
            ),
          ),
        );
        return;
      }

      if (result.hasGooglePlayUpdate && result.playUpdateInfo != null) {
        await service.startGooglePlayUpdate(result.playUpdateInfo!);
        return;
      }

      if (AppEnvironment.isGooglePlay || AppEnvironment.isWeb) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.updateAlreadyLatest)),
        );
        return;
      }

      if (result.isLatest) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.updateAlreadyLatest)),
        );
        return;
      }

      final release =
          result.githubRelease ?? await service.getLatestGithubRelease();
      if (!mounted) return;
      if (release != null) {
        await GithubUpdateAlertDialog.show(context, release);
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.updateAvailableTitle}: v${result.latestVersion}',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.updateCheckFailed}: $e')),
      );
    } finally {
      if (mounted) setState(() => _isCheckingUpdate = false);
    }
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
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 15.5,
          height: 1.3,
          fontWeight: FontWeight.w500,
          color: enabled ? (titleColor ?? cs.onSurface) : cs.onSurface.withValues(alpha: 0.38),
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
      useRootNavigator: false,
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
                  ? (profile!.userType == AppLocalizations.of(context).profileStudentRole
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
      useRootNavigator: false,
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
      useRootNavigator: false,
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
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsClearCache),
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

  void _showClearAllDataDialog(BuildContext context, AppLocalizations l10n) {
    final cs = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_forever_outlined, color: cs.error, size: 32),
        title: Text(l10n.settingsClearAllConfirmTitle),
        content: Text(l10n.settingsClearAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _performClearAllAppData();
            },
            child: Text(l10n.settingsClearAllConfirmAction),
          ),
        ],
      ),
    );
  }

  Future<void> _performClearAllAppData() async {
    setState(() => _isResettingApp = true);
    try {
      // 1. 清除所有離線快取（課表、行事曆、場地、新聞等）
      final cache = ref.read(cacheServiceProvider);
      await Future.wait(_clearableBoxes.map(cache.clear));

      // 2. 登出並停止/清除 IRS 監控課程與桌面小工具
      await ref.read(authControllerProvider.notifier).logout();

      // 3. 清除所有安全儲存（含記住的帳號密碼與 token）
      try {
        await const FlutterSecureStorage().deleteAll();
      } catch (_) {}

      // 4. 清除所有 SharedPreferences 偏好設定
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
      } catch (_) {}

      // 5. 還原各 Provider 狀態至初始預設值
      await ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
      await ref.read(localeProvider.notifier).setLanguageCode(null);
      await ref.read(irsSmartRecommendProvider.notifier).setEnabled(true);
      await ref.read(examSuiteEnabledProvider.notifier).setEnabled(false);
      await ref.read(classReminderProvider.notifier).resetToInitial();

      if (!mounted) return;
      context.go(RoutePaths.welcome);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isResettingApp = false);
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
      useRootNavigator: false,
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
