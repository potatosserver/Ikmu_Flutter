// 關於 Ikmu Plus 頁面（仿 Metrolist-KMP Material 3 Expressive 排版）

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_environment.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/pages/legal_document_page.dart';
import '../../../shared/widgets/github_icon.dart';
import '../../../shared/widgets/instagram_icon.dart';
import '../../../shared/widgets/google_play_icon.dart';
import '../../../shared/widgets/kmu_logo.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/setting_group_card.dart';
import '../../auth/pages/welcome_page.dart';
import 'changelog_page.dart';

/// 關於頁頂部三顆資訊膠囊的格式化工具（支援 Android 與 Web 模擬器）
class AboutBadgeResolver {
  AboutBadgeResolver._();

  /// 無法取得動態資訊時的佔位文字（避免回退到過時的常數版本或硬編碼架構）
  static const String unknownPlaceholder = '—';

  /// 格式化版本字串；空值或空白時回傳佔位文字，避免顯示過時版本
  static String formatVersion(String? rawVersion) {
    final normalized = rawVersion?.split('+').first.trim() ?? '';
    return normalized.isEmpty ? unknownPlaceholder : normalized;
  }

  /// 格式化架構膠囊文字
  ///
  /// - Web 模擬器固定顯示 `Web Simulator`
  /// - Android 取 `supportedAbis` 第一個非空項目並轉成大寫（例如 `arm64-v8a` → `ARM64-V8A`）
  static String formatArchitecture({
    required bool isWebSimulator,
    Iterable<String>? supportedAbis,
  }) {
    if (isWebSimulator) {
      return 'Web Simulator';
    }
    if (supportedAbis != null) {
      for (final abi in supportedAbis) {
        final trimmed = abi.trim();
        if (trimmed.isNotEmpty) {
          return trimmed.toUpperCase();
        }
      }
    }
    return unknownPlaceholder;
  }

  /// 格式化通道膠囊文字
  static String formatChannel({
    required String rawChannel,
    required bool isWebSimulator,
  }) {
    return AppEnvironment.formatDisplayChannel(
      rawChannel,
      isWebSimulator: isWebSimulator,
    );
  }
}

class AboutPage extends StatefulWidget {
  const AboutPage({
    super.key,
    @visibleForTesting this.versionLoader,
    @visibleForTesting this.supportedAbisLoader,
    @visibleForTesting this.isWebSimulatorOverride,
    @visibleForTesting this.rawChannelOverride,
    @visibleForTesting this.targetPlatformOverride,
  });

  final Future<String?> Function()? versionLoader;
  final Future<List<String>> Function()? supportedAbisLoader;
  final bool? isWebSimulatorOverride;
  final String? rawChannelOverride;
  final TargetPlatform? targetPlatformOverride;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = AboutBadgeResolver.unknownPlaceholder;
  late String _architecture;

  bool get _isWebSimulator =>
      widget.isWebSimulatorOverride ?? AppEnvironment.isWebSimulator;

  TargetPlatform get _targetPlatform =>
      widget.targetPlatformOverride ?? defaultTargetPlatform;

  String get _channelLabel {
    if (widget.rawChannelOverride == null &&
        widget.isWebSimulatorOverride == null) {
      return AppEnvironment.displayChannel;
    }
    return AboutBadgeResolver.formatChannel(
      rawChannel: widget.rawChannelOverride ?? AppEnvironment.channel,
      isWebSimulator: _isWebSimulator,
    );
  }

  @override
  void initState() {
    super.initState();
    _architecture = _isWebSimulator
        ? 'Web Simulator'
        : AboutBadgeResolver.unknownPlaceholder;
    _loadVersion();
    _loadArchitecture();
  }

  Future<void> _loadVersion() async {
    try {
      final rawVersion = widget.versionLoader != null
          ? await widget.versionLoader!()
          : (await PackageInfo.fromPlatform()).version;
      final formatted = AboutBadgeResolver.formatVersion(rawVersion);
      if (mounted && formatted != _version) {
        setState(() => _version = formatted);
      }
    } catch (_) {}
  }

  Future<void> _loadArchitecture() async {
    if (_isWebSimulator || _targetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      final supportedAbis = widget.supportedAbisLoader != null
          ? await widget.supportedAbisLoader!()
          : (await DeviceInfoPlugin().androidInfo).supportedAbis;
      final formatted = AboutBadgeResolver.formatArchitecture(
        isWebSimulator: false,
        supportedAbis: supportedAbis,
      );
      if (mounted && formatted != _architecture) {
        setState(() => _architecture = formatted);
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
                          AppLocalizations.of(context).l10nAuto_297b4661,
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
              _buildCreatorLinkButton(
                sheetCtx: sheetCtx,
                url: 'https://github.com/potatosserver',
                bgColor: cs.primaryContainer,
                fgColor: cs.onPrimaryContainer,
                icon: GitHubIcon(size: 20, color: cs.onPrimaryContainer),
                label: AppLocalizations.of(context).l10nAuto_362561e5,
                theme: theme,
              ),
              const SizedBox(height: 10),
              _buildCreatorLinkButton(
                sheetCtx: sheetCtx,
                url: 'https://potatosserver.github.io',
                bgColor: cs.secondaryContainer,
                fgColor: cs.onSecondaryContainer,
                icon: Icon(
                  Icons.language_rounded,
                  size: 20,
                  color: cs.onSecondaryContainer,
                ),
                label: AppLocalizations.of(context).l10nAuto_9a476449,
                theme: theme,
              ),
              const SizedBox(height: 10),
              _buildCreatorLinkButton(
                sheetCtx: sheetCtx,
                url: 'https://www.instagram.com/andrewcho0531',
                bgColor: cs.tertiaryContainer,
                fgColor: cs.onTertiaryContainer,
                icon: InstagramIcon(size: 20, color: cs.onTertiaryContainer),
                label: 'Instagram',
                theme: theme,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreatorLinkButton({
    required BuildContext sheetCtx,
    required String url,
    required Color bgColor,
    required Color fgColor,
    required Widget icon,
    required String label,
    required ThemeData theme,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.tonal(
        onPressed: () {
          Navigator.of(sheetCtx).pop();
          _launch(url);
        },
        style: FilledButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
        ),
        child: Row(
          children: [
            SizedBox(width: 24, child: Center(child: icon)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: fgColor.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final cardColor = isDark ? cs.surfaceContainer : cs.surfaceContainerLowest;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(AppLocalizations.of(context).settingsAboutApp),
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
                    _PillBadge(label: _architecture, isAccent: false),
                    _PillBadge(label: _channelLabel, isAccent: true),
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
                  label: AppLocalizations.of(context).l10nAuto_8c2c017a,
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
              AppLocalizations.of(context).l10nAuto_874cc141,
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
                            AppLocalizations.of(context).l10nAuto_297b4661,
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
            title: AppLocalizations.of(context).l10nAuto_f16253a4,
            children: [
              ListTile(
                leading: Icon(Icons.history_rounded, color: cs.onSurfaceVariant),
                title: Text(AppLocalizations.of(context).l10nAuto_1e21fe37),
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
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LegalDocumentPage(
                      type: LegalDocumentType.privacyPolicy,
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.description_outlined, color: cs.onSurfaceVariant),
                title: Text(l10n.settingsTerms),
                trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LegalDocumentPage(
                      type: LegalDocumentType.termsOfService,
                    ),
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
