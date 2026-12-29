// 版本日誌頁面（解析 CHANGELOG.md，特別突顯最新版本並提供歷史版本 BottomSheet 詳情）

import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/m3_expressive.dart';

class _ChangelogRelease {
  const _ChangelogRelease({
    required this.version,
    required this.date,
    required this.items,
  });

  final String version;
  final String date;
  final List<String> items;
}

class ChangelogPage extends StatefulWidget {
  const ChangelogPage({super.key});

  @override
  State<ChangelogPage> createState() => _ChangelogPageState();
}

class _ChangelogPageState extends State<ChangelogPage> {
  List<_ChangelogRelease> _releases = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('CHANGELOG.md');
      final parsed = _parseChangelog(raw);
      if (mounted) {
        setState(() {
          _releases = parsed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<_ChangelogRelease> _parseChangelog(String raw) {
    final lines = raw.split('\n');
    final releases = <_ChangelogRelease>[];
    String? currentVersion;
    String currentDate = '';
    var currentItems = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();
      final headerMatch = RegExp(r'^##\s+([^\s-]+)(?:\s*-\s*(.+))?$').firstMatch(trimmed);
      if (headerMatch != null) {
        if (currentVersion != null) {
          releases.add(
            _ChangelogRelease(
              version: currentVersion,
              date: currentDate,
              items: currentItems,
            ),
          );
        }
        currentVersion = headerMatch.group(1)?.trim() ?? '';
        currentDate = headerMatch.group(2)?.trim() ?? '';
        currentItems = <String>[];
      } else if (trimmed.startsWith('- ') && currentVersion != null) {
        currentItems.add(trimmed.substring(2).trim());
      }
    }
    if (currentVersion != null) {
      releases.add(
        _ChangelogRelease(
          version: currentVersion,
          date: currentDate,
          items: currentItems,
        ),
      );
    }
    return releases;
  }

  String _relativeDate(String dateStr, bool isEn) {
    if (dateStr.isEmpty) return '';
    final parsed = DateTime.tryParse(dateStr);
    if (parsed == null) return dateStr;
    final days = DateTime.now().difference(parsed).inDays;
    if (days <= 0) return AppLocalizations.of(context).l10nAuto_2990271e(dateStr);
    if (days < 30) return AppLocalizations.of(context).l10nAuto_00c4327b(dateStr, days);
    final months = (days / 30).floor();
    return AppLocalizations.of(context).l10nAuto_80776da1(dateStr, months);
  }

  Widget _buildRichLine(BuildContext context, String text, {Color? color}) {
    final baseStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color ?? Theme.of(context).colorScheme.onSurface,
          height: 1.45,
        );
    final codeStyle = baseStyle?.copyWith(
      fontFamily: 'monospace',
      fontSize: (baseStyle.fontSize ?? 14) - 1,
      fontWeight: FontWeight.w600,
    );

    final parts = text.split('`');
    if (parts.length <= 1) {
      return Text(text, style: baseStyle);
    }
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(TextSpan(text: parts[i], style: i.isOdd ? codeStyle : baseStyle));
    }
    return Text.rich(TextSpan(children: spans));
  }

  Future<void> _showReleaseSheet(
    BuildContext context,
    _ChangelogRelease release,
    bool isEn,
  ) async {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.88,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
          children: [
            Text(
              isEn
                  ? "What's new in Ikmu Plus ${release.version}"
                  : AppLocalizations.of(context).l10nUi_eb36dc59(release.version),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (release.date.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                _relativeDate(release.date, isEn),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 18),
            for (final item in release.items) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(child: _buildRichLine(ctx, item)),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final latest = _releases.isNotEmpty ? _releases.first : null;
    final history = _releases.length > 1 ? _releases.sublist(1) : const <_ChangelogRelease>[];

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(AppLocalizations.of(context).l10nAuto_1e21fe37),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: [
                if (latest != null) ...[
                  // 最新更新特別突顯卡片
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                AppLocalizations.of(context).l10nAuto_17ad56a1,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: cs.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'v${latest.version}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: cs.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            if (latest.date.isNotEmpty)
                              Text(
                                latest.date,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: cs.onPrimaryContainer.withValues(alpha: 0.8),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (final item in latest.items) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 7, right: 8),
                                child: Container(
                                  width: 5.5,
                                  height: 5.5,
                                  decoration: BoxDecoration(
                                    color: cs.onPrimaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _buildRichLine(
                                  context,
                                  item,
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                if (history.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(
                      AppLocalizations.of(context).l10nAuto_20fd5acb,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  M3SegmentedContainer(
                    children: [
                      for (final rel in history)
                        ListTile(
                          title: Text(
                            rel.version,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${AppLocalizations.of(context).l10nAuto_dd3e9af9} · ${_relativeDate(rel.date, isEn)}',
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: cs.onSurfaceVariant,
                          ),
                          onTap: () => _showReleaseSheet(context, rel, isEn),
                        ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
