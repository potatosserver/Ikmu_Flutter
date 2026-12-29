// 儲存空間與快取管理頁面（列出各快取項目與大小、支援個別清除，並標示受保護不可刪除資料）

import 'dart:io';

import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/setting_group_card.dart';

class StorageCachePage extends StatefulWidget {
  const StorageCachePage({super.key});

  @override
  State<StorageCachePage> createState() => _StorageCachePageState();
}

class _StorageCachePageState extends State<StorageCachePage> {
  bool _loading = true;
  Map<String, int> _boxBytes = const {};
  int _tempBytes = 0;
  int _prefsBytes = 0;

  @override
  void initState() {
    super.initState();
    _loadSizes();
  }

  Future<void> _loadSizes() async {
    setState(() => _loading = true);
    final boxBytes = await CacheService.instance.getBoxSizesBytes();
    int tempBytes = 0;
    try {
      final tempDir = await getTemporaryDirectory();
      tempBytes = await _dirSize(tempDir);
    } catch (_) {}

    int prefsBytes = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys()) {
        final v = prefs.get(k);
        prefsBytes += k.length + (v?.toString().length ?? 0);
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _boxBytes = boxBytes;
      _tempBytes = tempBytes;
      _prefsBytes = prefsBytes;
      _loading = false;
    });
  }

  Future<int> _dirSize(Directory dir) async {
    if (!await dir.exists()) return 0;
    int total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } catch (_) {}
      }
    }
    return total;
  }

  Future<void> _clearBox(String boxName) async {
    await CacheService.instance.clearBox(boxName);
    await _loadSizes();
  }

  Future<void> _clearTemp() async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        await for (final entity in tempDir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {}
    await _loadSizes();
  }

  Future<void> _clearAll() async {
    await CacheService.instance.clearBox(CacheBoxes.courses.name);
    await CacheService.instance.clearBox(CacheBoxes.calendar.name);
    await CacheService.instance.clearBox(CacheBoxes.campusInfo.name);
    await _clearTemp();
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? cs.surfaceContainer : cs.surfaceContainerLowest;

    final coursesBytes = _boxBytes[CacheBoxes.courses.name] ?? 0;
    final calendarBytes = _boxBytes[CacheBoxes.calendar.name] ?? 0;
    final campusBytes = _boxBytes[CacheBoxes.campusInfo.name] ?? 0;
    final totalClearable =
        coursesBytes + calendarBytes + campusBytes + _tempBytes;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(AppLocalizations.of(context).l10nAuto_a05ec2c7),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: [
                // 總覽 Hero 卡片
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).l10nAuto_a4ba287c,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatBytes(totalClearable),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton.tonalIcon(
                          onPressed: totalClearable > 0 ? _clearAll : null,
                          icon: const Icon(Icons.cleaning_services_outlined),
                          label: Text(
                            AppLocalizations.of(context).l10nAuto_64f8ef2a,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 可個別清除的快取項目
                SettingGroupCard(
                  title: AppLocalizations.of(context).l10nAuto_0e850385,
                  children: [
                    _CacheItemTile(
                      icon: Icons.schedule_outlined,
                      title: AppLocalizations.of(context).l10nAuto_023945a0,
                      sizeText: _formatBytes(coursesBytes),
                      canClear: coursesBytes > 0,
                      onClear: () => _clearBox(CacheBoxes.courses.name),
                    ),
                    _CacheItemTile(
                      icon: Icons.calendar_today_outlined,
                      title: AppLocalizations.of(context).l10nAuto_c8a0258d,
                      sizeText: _formatBytes(calendarBytes),
                      canClear: calendarBytes > 0,
                      onClear: () => _clearBox(CacheBoxes.calendar.name),
                    ),
                    _CacheItemTile(
                      icon: Icons.campaign_outlined,
                      title: AppLocalizations.of(context).l10nAuto_a069b003,
                      sizeText: _formatBytes(campusBytes),
                      canClear: campusBytes > 0,
                      onClear: () => _clearBox(CacheBoxes.campusInfo.name),
                    ),
                    _CacheItemTile(
                      icon: Icons.folder_outlined,
                      title: AppLocalizations.of(context).l10nAuto_198bd7c8,
                      sizeText: _formatBytes(_tempBytes),
                      canClear: _tempBytes > 0,
                      onClear: _clearTemp,
                    ),
                  ],
                ),

                // 不可個別清除的受保護資料
                SettingGroupCard(
                  title: AppLocalizations.of(context).l10nAuto_e15e3524,
                  children: [
                    ListTile(
                      leading: Icon(Icons.lock_outline_rounded, color: cs.onSurfaceVariant),
                      title: Text(AppLocalizations.of(context).l10nAuto_436a1327),
                      subtitle: Text(
                        AppLocalizations.of(context).l10nAuto_ecc034a2,
                      ),
                      trailing: Text(
                        AppLocalizations.of(context).l10nAuto_45e0dae5,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.tune_rounded, color: cs.onSurfaceVariant),
                      title: Text(AppLocalizations.of(context).l10nAuto_963d51b4),
                      subtitle: Text(
                        AppLocalizations.of(context).l10nAuto_217ec283,
                      ),
                      trailing: Text(
                        _formatBytes(_prefsBytes),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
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

class _CacheItemTile extends StatelessWidget {
  const _CacheItemTile({
    required this.icon,
    required this.title,
    required this.sizeText,
    required this.canClear,
    required this.onClear,
  });

  final IconData icon;
  final String title;
  final String sizeText;
  final bool canClear;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: cs.onSurfaceVariant),
      title: Text(title),
      subtitle: Text(sizeText),
      trailing: IconButton(
        icon: Icon(
          Icons.delete_outline_rounded,
          color: canClear ? cs.error : cs.onSurfaceVariant.withValues(alpha: 0.35),
        ),
        onPressed: canClear ? onClear : null,
      ),
    );
  }
}
