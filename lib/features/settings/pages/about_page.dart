// 關於 Ikmu Plus 頁面（仿 Metrolist-KMP Material 3 Expressive 排版）

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/github_icon.dart';
import '../../../shared/widgets/google_play_icon.dart';
import '../../../shared/widgets/kmu_logo.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../../shared/widgets/setting_group_card.dart';
import '../../auth/pages/welcome_page.dart';
import 'changelog_page.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = '1.3.3';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() => _version = info.version);
      }
    } catch (_) {}
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _showCreatorSheet(BuildContext context) async {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  M3ScallopedAvatar(
                    size: 96,
                    lobes: 12,
                    amplitudeRatio: 0.024,
                    rotateBorder: true,
                    borderColor: Theme.of(context).colorScheme.outlineVariant,
                    borderWidth: 1.5,
                    backgroundColor: cs.primaryContainer,
                    child: Image.asset(
                      'assets/images/creator_avatar.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Andrew Cho (卓稟鈞)',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEn ? 'Creator of Ikmu Plus' : 'Ikmu Plus 創作者',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _launch('https://github.com/potatosserver');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primaryContainer,
                    foregroundColor: cs.onPrimaryContainer,
                    shape: const StadiumBorder(),
                  ),
                  icon: GitHubIcon(size: 20, color: cs.onPrimaryContainer),
                  label: Text(isEn ? 'Open GitHub Profile' : '開啟 GitHub 主頁'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _launch('https://potatosserver.github.io');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.secondaryContainer,
                    foregroundColor: cs.onSecondaryContainer,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.language_rounded, size: 20),
                  label: Text(isEn ? 'Open Personal Website' : '開啟個人網站'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final l10n = AppLocalizations.of(context);
    final cardColor = isDark ? cs.surfaceContainer : cs.surfaceContainerLowest;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'About Ikmu Plus' : '關於 Ikmu Plus'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // 頂部 Hero 卡片
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                const KmuLogo(size: 168),
                const SizedBox(height: 18),
                Text(
                  'Ikmu Plus',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _PillBadge(label: _version, isAccent: false),
                    const _PillBadge(label: 'ARM64-V8A', isAccent: false),
                    const _PillBadge(label: 'Release', isAccent: true),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 三欄連接式動作按鈕（Google Play / GitHub / 個人網站）
          Row(
            children: [
              Expanded(
                child: _ActionTile(
                  icon: GooglePlayIcon(
                    size: 24,
                    color: cs.onPrimaryContainer,
                  ),
                  label: 'Google Play',
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(24),
                    right: Radius.circular(6),
                  ),
                  onTap: () => _launch(
                    'https://play.google.com/store/apps/details?id=com.potatossever.ikmuplus',
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _ActionTile(
                  icon: GitHubIcon(
                    size: 24,
                    color: cs.onPrimaryContainer,
                  ),
                  label: 'GitHub',
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _launch(
                    'https://github.com/potatosserver/Ikmu_Flutter',
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _ActionTile(
                  icon: Icon(
                    Icons.language_rounded,
                    size: 24,
                    color: cs.onPrimaryContainer,
                  ),
                  label: isEn ? 'CBT Guide' : '封測指南',
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(6),
                    right: Radius.circular(24),
                  ),
                  onTap: () => _launch(
                    'https://potatosserver.github.io/Ikmu_Flutter/CBT_Guide.html',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 創作者區塊
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              isEn ? 'Creator' : '創作者',
              style: theme.textTheme.titleSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Material(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _showCreatorSheet(context),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    M3ScallopedAvatar(
                      size: 96,
                      lobes: 12,
                      amplitudeRatio: 0.024,
                      rotateBorder: true,
                      borderColor: Theme.of(context).colorScheme.outlineVariant,
                      borderWidth: 1.5,
                      backgroundColor: cs.primaryContainer,
                      child: Image.asset(
                        'assets/images/creator_avatar.webp',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Andrew Cho (卓稟鈞)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isEn ? 'Creator of Ikmu Plus' : 'Ikmu Plus 創作者',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          SettingGroupCard(
            title: isEn ? 'More' : '更多資訊',
            children: [
              ListTile(
                leading: Icon(Icons.history_rounded, color: cs.onSurfaceVariant),
                title: Text(isEn ? 'Changelog' : '版本日誌'),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ChangelogPage(),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.privacy_tip_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsPrivacy),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => showDialog<void>(
                  context: context,
                  useRootNavigator: false,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.settingsPrivacy),
                    content: Text(
                      isEn
                          ? 'Ikmu Plus stores your session token, schedule, and public campus info caches locally on your device.'
                          : 'Ikmu Plus 僅於本機儲存登入憑證、課表與校園公開資訊快取，不會上傳個人資料至第三方伺服器。',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(isEn ? 'Close' : '關閉'),
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.description_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsTerms),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => showDialog<void>(
                  context: context,
                  useRootNavigator: false,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.settingsTerms),
                    content: Text(
                      isEn
                          ? 'Ikmu Plus is an unofficial KMU campus companion app provided as-is.'
                          : 'Ikmu Plus 為高醫校園輔助工具，僅供校務查詢與課堂互動使用。',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(isEn ? 'Close' : '關閉'),
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.replay_rounded, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsViewWelcome),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WelcomePage(fromSettings: true),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.isAccent,
  });

  final String label;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isAccent ? cs.primaryContainer : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isAccent ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.borderRadius,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.primaryContainer,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 82,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(height: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
