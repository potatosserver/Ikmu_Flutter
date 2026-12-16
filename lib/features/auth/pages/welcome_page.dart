// 歡迎頁面（參考 YouBike-Flutter 簡約 Material 3 歡迎頁設計）
// 首次安裝啟動時顯示，也可於「設定 → 重設 App → 查看歡迎頁面」隨時重新檢視。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/services/class_reminder_service.dart';
import '../../../routing/route_paths.dart';
import '../../../shared/pages/legal_document_page.dart';
import '../../../shared/widgets/kmu_logo.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key, this.fromSettings = false});

  /// 是否由「設定 → 重設 App → 查看歡迎頁面」手動開啟
  final bool fromSettings;

  Future<void> _onGetStarted(BuildContext context, WidgetRef ref) async {
    final reminderNotifier = ref.read(classReminderProvider.notifier);
    await reminderNotifier.markWelcomeSeen();
    if (!context.mounted) return;

    final isLoggedIn = ref.read(authControllerProvider).isLoggedIn;
    if (isLoggedIn) {
      // 已登入狀態下點擊「開始使用」：重新進入權限與提醒引導流程（對齊 YouBike 設計）
      await reminderNotifier.resetPostLoginSetupOnly();
      if (context.mounted) {
        context.go(RoutePaths.postLoginSetup);
      }
    } else {
      context.go(RoutePaths.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness:
            isLight ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: fromSettings
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: l10n.commonClose,
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(RoutePaths.settings);
                    }
                  },
                ),
              )
            : null,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 128,
                      height: 128,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cs.primaryContainer.withValues(alpha: 0.38),
                      ),
                      child: const KmuLogo(size: 216),
                    )
                        .animate()
                        .fadeIn(duration: 420.ms)
                        .scale(
                          begin: const Offset(0.84, 0.84),
                          end: const Offset(1.0, 1.0),
                          duration: 500.ms,
                          curve: Curves.easeOutBack,
                        ),
                    const SizedBox(height: 32),
                    Text(
                      l10n.welcomeTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 120.ms, duration: 380.ms)
                        .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 14),
                    Text(
                      l10n.welcomeMessage,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.55,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 380.ms)
                        .slideY(begin: 0.15, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 28),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _FeatureBadge(
                          icon: Icons.calendar_view_week_outlined,
                          label: l10n.welcomeFeatureSchedule,
                        ),
                        _FeatureBadge(
                          icon: Icons.alarm_outlined,
                          label: l10n.welcomeFeatureReminder,
                        ),
                        _FeatureBadge(
                          icon: Icons.quiz_outlined,
                          label: l10n.welcomeFeatureIrs,
                        ),
                      ],
                    ).animate().fadeIn(delay: 280.ms, duration: 380.ms),
                    const SizedBox(height: 44),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => _onGetStarted(context, ref),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          l10n.welcomeGetStarted,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 340.ms, duration: 360.ms),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LegalDocumentPage(
                                type: LegalDocumentType.privacyPolicy,
                              ),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            textStyle: Theme.of(context).textTheme.bodySmall,
                          ),
                          child: Text(l10n.settingsPrivacy),
                        ),
                        Text(
                          '·',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LegalDocumentPage(
                                type: LegalDocumentType.termsOfService,
                              ),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            textStyle: Theme.of(context).textTheme.bodySmall,
                          ),
                          child: Text(l10n.settingsTerms),
                        ),
                      ],
                    ).animate().fadeIn(delay: 380.ms, duration: 340.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
