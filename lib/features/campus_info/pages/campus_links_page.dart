// 常用網站頁面（內建高醫常用系統連結＋使用者自訂書籤，皆可直接於 App 內建瀏覽器開啟）
// - 校務資訊系統（WAC）：支援自動填入高醫帳密一鍵登入
// - 高醫數位學習平台（E-Learning）：支援自動填入高醫帳密一鍵登入（若系統啟用驗證碼則自動停手交由使用者操作）

import 'dart:convert';

import 'package:flutter/material.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../core/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/review_demo_account.dart';
import '../../../core/config/app_environment.dart';
import '../../../core/providers.dart';
import '../../../shared/pages/in_app_webview_page.dart';
import '../../../shared/widgets/setting_group_card.dart';

class CampusWebLink {
  const CampusWebLink({
    required this.titleZh,
    required this.titleEn,
    required this.subtitleZh,
    required this.subtitleEn,
    required this.url,
    this.urlEn,
    this.icon = Icons.public_rounded,
    this.isCustom = false,
    this.autoLoginStrategy,
  });

  factory CampusWebLink.fromCustomJson(Map<String, dynamic> json) {
    final title = json['title']?.toString() ?? '';
    final url = json['url']?.toString() ?? '';
    return CampusWebLink(
      titleZh: title,
      titleEn: title,
      subtitleZh: url,
      subtitleEn: url,
      url: url,
      icon: Icons.bookmark_outline_rounded,
      isCustom: true,
    );
  }

  final String titleZh;
  final String titleEn;
  final String subtitleZh;
  final String subtitleEn;
  final String url;
  final String? urlEn;
  final IconData icon;
  final bool isCustom;
  final WebAutoLoginStrategy? autoLoginStrategy;

  String localizedTitle({required bool isEn}) => isEn ? titleEn : titleZh;
  String localizedSubtitle({required bool isEn}) =>
      isEn ? subtitleEn : subtitleZh;
  String localizedUrl({required bool isEn}) =>
      (isEn && urlEn != null && urlEn!.isNotEmpty) ? urlEn! : url;
}

class CampusLinksPage extends ConsumerStatefulWidget {
  const CampusLinksPage({super.key});

  @override
  ConsumerState<CampusLinksPage> createState() => _CampusLinksPageState();
}

class _CampusLinksPageState extends ConsumerState<CampusLinksPage> {
  static const String _customLinksPrefKey = 'kmu_custom_web_links_v1';

  /// 內建高醫常用網站清單（後續可隨時擴充）
  List<CampusWebLink> _buildBuiltInLinks(AppLocalizations l10n) => <CampusWebLink>[
    CampusWebLink(
      titleZh: l10n.campusLinkWacTitle,
      titleEn: l10n.campusLinkWacTitle,
      subtitleZh: l10n.campusLinkWacSubtitle,
      subtitleEn: l10n.campusLinkWacSubtitle,
      url: 'https://wac.kmu.edu.tw/loginnew.php?PNO=indexstuv2.php&usertype=stu&lang=zh',
      urlEn: 'https://wac.kmu.edu.tw/loginnew.php?PNO=indexstuv2.php&usertype=stu&lang=en',
      icon: Icons.school_outlined,
      autoLoginStrategy: WebAutoLoginStrategy.wac,
    ),
    CampusWebLink(
      titleZh: l10n.campusLinkElearningTitle,
      titleEn: l10n.campusLinkElearningTitle,
      subtitleZh: l10n.campusLinkElearningSubtitle,
      subtitleEn: l10n.campusLinkElearningSubtitle,
      url: 'https://wm.kmu.edu.tw/moocs/#/home',
      icon: Icons.menu_book_outlined,
      autoLoginStrategy: WebAutoLoginStrategy.elearning,
    ),
  ];

  List<CampusWebLink> _customLinks = <CampusWebLink>[];

  @override
  void initState() {
    super.initState();
    _loadCustomLinks();
  }

  Future<void> _loadCustomLinks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_customLinksPrefKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List && mounted) {
        setState(() {
          _customLinks = decoded
              .whereType<Map>()
              .map(
                (e) => CampusWebLink.fromCustomJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .where((e) => e.url.isNotEmpty)
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _saveCustomLinks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _customLinks
            .map((e) => <String, String>{'title': e.titleZh, 'url': e.url})
            .toList(),
      );
      await prefs.setString(_customLinksPrefKey, encoded);
    } catch (_) {}
  }

  Future<void> _showAddLinkDialog({required bool isEn}) async {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController(text: 'https://');

    final added = await showDialog<CampusWebLink>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).l10nAuto_914c7020),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).l10nAuto_35d93833,
                hintText: AppLocalizations.of(context).l10nAuto_5b87c8b3,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urlCtrl,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).l10nAuto_8307a946,
                hintText: 'https://...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).commonCancel),
          ),
          FilledButton(
            onPressed: () {
              var url = urlCtrl.text.trim();
              if (url.isEmpty || url == 'https://') return;
              if (!url.startsWith('http://') && !url.startsWith('https://')) {
                url = 'https://$url';
              }
              final title = titleCtrl.text.trim().isNotEmpty
                  ? titleCtrl.text.trim()
                  : (Uri.tryParse(url)?.host ?? url);
              Navigator.pop(
                ctx,
                CampusWebLink(
                  titleZh: title,
                  titleEn: title,
                  subtitleZh: url,
                  subtitleEn: url,
                  url: url,
                  icon: Icons.bookmark_outline_rounded,
                  isCustom: true,
                ),
              );
            },
            child: Text(AppLocalizations.of(context).l10nAuto_aa52605b),
          ),
        ],
      ),
    );

    titleCtrl.dispose();
    urlCtrl.dispose();

    if (added != null && mounted) {
      setState(() => _customLinks.add(added));
      await _saveCustomLinks();
    }
  }

  Future<void> _deleteCustomLink(int index) async {
    setState(() => _customLinks.removeAt(index));
    await _saveCustomLinks();
  }

  void _openLink(CampusWebLink link, {required bool isEn}) {
    WebAutoLoginConfig? autoLogin;
    if (link.autoLoginStrategy != null) {
      final auth = ref.read(authControllerProvider);
      final userId = auth.userId ?? '';
      final password = auth.password ?? '';
      if (userId.isNotEmpty &&
          password.isNotEmpty &&
          !ReviewDemoAccount.isDemoUser(userId)) {
        final strategy = link.autoLoginStrategy!;
        autoLogin = WebAutoLoginConfig(
          allowedHost: strategy == WebAutoLoginStrategy.wac
              ? 'wac.kmu.edu.tw'
              : 'wm.kmu.edu.tw',
          requiredPathPrefix: strategy == WebAutoLoginStrategy.wac
              ? '/loginnew.php'
              : '/moocs',
          userId: userId,
          password: password,
          strategy: strategy,
        );
      }
    }

    InAppWebViewPage.open(
      context,
      url: link.localizedUrl(isEn: isEn),
      title: link.localizedTitle(isEn: isEn),
      autoLogin: autoLogin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        leading: const AppBackButton(),
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(AppLocalizations.of(context).homeActionLinks),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: AppLocalizations.of(context).l10nAuto_c5742048,
            onPressed: () => _showAddLinkDialog(isEn: isEn),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            SettingGroupCard(
              title: AppLocalizations.of(context).l10nAuto_cf53b4db,
              children: _buildBuiltInLinks(AppLocalizations.of(context))
                  .map((link) => _buildLinkTile(context, link, isEn: isEn))
                  .toList(),
            ),
            if (_customLinks.isNotEmpty)
              SettingGroupCard(
                title: AppLocalizations.of(context).l10nAuto_b7920475,
                children: List<Widget>.generate(_customLinks.length, (i) {
                  final link = _customLinks[i];
                  return _buildLinkTile(
                    context,
                    link,
                    isEn: isEn,
                    onDelete: () => _deleteCustomLink(i),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkTile(
    BuildContext context,
    CampusWebLink link, {
    required bool isEn,
    VoidCallback? onDelete,
  }) {
    final cs = Theme.of(context).colorScheme;
    final targetUrl = link.localizedUrl(isEn: isEn);
    final host = Uri.tryParse(targetUrl)?.host ?? targetUrl;
    final auth = ref.watch(authControllerProvider);
    final showAutoLoginBadge = link.autoLoginStrategy != null &&
        !AppEnvironment.isWebSimulator &&
        !ReviewDemoAccount.isDemoUser(auth.userId);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(link.icon, color: cs.onPrimaryContainer, size: 22),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              link.localizedTitle(isEn: isEn),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5),
            ),
          ),
          if (showAutoLoginBadge)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: cs.tertiaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                AppLocalizations.of(context).l10nAuto_0ca846b7,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onTertiaryContainer,
                ),
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Text(
            link.localizedSubtitle(isEn: isEn),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 3),
          Text(
            host,
            style: TextStyle(
              fontSize: 11.5,
              color: cs.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onDelete != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: cs.error,
              ),
              onPressed: onDelete,
            ),
          IconButton(
            icon: Icon(
              Icons.open_in_new_rounded,
              size: 19,
              color: cs.onSurfaceVariant,
            ),
            tooltip: AppLocalizations.of(context).l10nAuto_95b40002,
            onPressed: () async {
              final uri = Uri.tryParse(targetUrl);
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
      onTap: () => _openLink(link, isEn: isEn),
    );
  }
}
