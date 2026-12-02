// 自動登入動畫歡迎頁
// 當使用者曾勾選「記住我」時，利用上次儲存的使用者資訊呈現流暢的品牌歡迎動畫，
// 避免閃過登入表單畫面。

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/kmu_logo.dart';

class AutoLoginWelcomePage extends ConsumerWidget {
  const AutoLoginWelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final profile = authState.cachedProfile ?? authState.userProfile;
    final displayName = profile?.userName.trim();
    final displayId = (profile?.userId ?? authState.userId)?.trim();
    final displayDept = profile?.deptName?.trim();
    final hasCachedUser =
        (displayName != null && displayName.isNotEmpty) ||
        (displayId != null && displayId.isNotEmpty);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? <Color>[
                    cs.surface,
                    cs.surfaceContainerLow,
                    cs.primaryContainer.withValues(alpha: 0.22),
                  ]
                : <Color>[
                    cs.primaryContainer.withValues(alpha: 0.35),
                    cs.surface,
                    cs.secondaryContainer.withValues(alpha: 0.25),
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    // 校徽呼吸光暈動畫
                    Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Container(
                          width: 148,
                          height: 148,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primary.withValues(alpha: 0.10),
                          ),
                        )
                            .animate(
                              onPlay: (controller) =>
                                  controller.repeat(reverse: true),
                            )
                            .scale(
                              begin: const Offset(0.92, 0.92),
                              end: const Offset(1.08, 1.08),
                              duration: 1600.ms,
                              curve: Curves.easeInOut,
                            ),
                        Container(
                          width: 120,
                          height: 120,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.surface,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: cs.primary.withValues(alpha: 0.16),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const KmuLogo(size: 104),
                        )
                            .animate()
                            .fadeIn(duration: 420.ms)
                            .scale(
                              begin: const Offset(0.82, 0.82),
                              end: const Offset(1.0, 1.0),
                              duration: 520.ms,
                              curve: Curves.easeOutBack,
                            ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // 品牌名稱或個人化歡迎詞
                    if (hasCachedUser) ...<Widget>[
                      Text(
                        displayName != null && displayName.isNotEmpty
                            ? l10n.homeWelcomeBack(displayName)
                            : l10n.appTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 140.ms, duration: 400.ms)
                          .slideY(begin: 0.25, end: 0, curve: Curves.easeOut),
                      const SizedBox(height: 10),
                      if (displayId != null && displayId.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            displayDept != null && displayDept.isNotEmpty
                                ? '$displayId · $displayDept'
                                : displayId,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 240.ms, duration: 380.ms)
                            .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                    ] else ...<Widget>[
                      Text(
                        l10n.appTitle,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 120.ms, duration: 380.ms),
                      const SizedBox(height: 6),
                      Text(
                        l10n.appSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 380.ms),
                    ],

                    const SizedBox(height: 36),

                    // 細緻進度條與狀態提示
                    SizedBox(
                      width: 180,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          backgroundColor: cs.surfaceContainerHighest,
                          color: cs.primary,
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms, duration: 360.ms),
                    const SizedBox(height: 14),
                    Text(
                      hasCachedUser
                          ? l10n.autoLoginSigningIn
                          : l10n.autoLoginChecking,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ).animate().fadeIn(delay: 340.ms, duration: 360.ms),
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
