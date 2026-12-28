// GitHub 版本更新對話框（參考 YouBike-Flutter 設計，僅於 GitHub 發行版使用）

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/services/update_checker_service.dart';
import '../../core/utils/logger.dart';

class GithubUpdateAlertDialog extends StatelessWidget {
  const GithubUpdateAlertDialog({super.key, required this.release});

  final GithubReleaseInfo release;

  static Future<void> show(BuildContext context, GithubReleaseInfo release) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => GithubUpdateAlertDialog(release: release),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AlertDialog(
      icon: Icon(Icons.system_update_rounded, size: 32, color: cs.primary),
      title: Text(l10n.updateAvailableTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.updateNewVersionLabel}: ${release.tagName}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              release.body.isNotEmpty
                  ? release.body
                  : l10n.updateReleaseDetailsFallback,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonLater),
        ),
        FilledButton(
          onPressed: () async {
            final uri = Uri.parse(release.htmlUrl);
            try {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            } catch (e) {
              logger.w('[UpdateDialog] 開啟更新連結失敗', error: e);
            }
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: Text(l10n.updateOpenGithub),
        ),
      ],
    );
  }
}
