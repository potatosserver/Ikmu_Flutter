import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core.dart';

/// 學校伺服器異常／離線繞過模式下顯示的「功能暫時無法使用」頁面元件
class OfflineLockedView extends ConsumerWidget {
  const OfflineLockedView({
    required this.featureName,
    super.key,
  });

  final String featureName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: cs.errorContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 32,
                    color: cs.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context).l10nAuto_9dac235e(featureName),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).l10nAuto_ec1bf88d,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () =>
                      ref.read(authControllerProvider.notifier).exitOfflineBypass(),
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: Text(AppLocalizations.of(context).l10nAuto_120e376d),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
