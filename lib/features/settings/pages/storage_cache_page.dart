// 儲存空間與快取管理頁面（列出各快取項目與大小、支援個別清除，並標示受保護不可刪除資料）

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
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
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final cardColor = isDark ? cs.surfaceContainer : cs.surfaceContainerLowest;

    final coursesBytes = _boxBytes[CacheBoxes.courses.name] ?? 0;
    final calendarBytes = _boxBytes[CacheBoxes.calendar.name] ?? 0;
    final campusBytes = _boxBytes[CacheBoxes.campusInfo.name] ?? 0;
    final totalClearable =
        coursesBytes + calendarBytes + campusBytes + _tempBytes;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEn ? 'Storage & Cache' : '儲存空間與快取'),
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
                        isEn ? 'Clearable Cache' : '可清除快取總計',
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
                            isEn ? 'Clear All Cache' : '清除全部快取',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 可個別清除的快取項目
                SettingGroupCard(
                  title: isEn ? 'Cache Items' : '可清除快取項目',
                  children: [
                    _CacheItemTile(
                      icon: Icons.schedule_outlined,
                      title: isEn ? 'Schedule & Catalog' : '課表與全校目錄快取',
                      sizeText: _formatBytes(coursesBytes),
                      canClear: coursesBytes > 0,
                      onClear: () => _clearBox(CacheBoxes.courses.name),
                    ),
                    _CacheItemTile(
                      icon: Icons.calendar_today_outlined,
                      title: isEn ? 'Academic Calendar' : '行事曆快取',
                      sizeText: _formatBytes(calendarBytes),
                      canClear: calendarBytes > 0,
                      onClear: () => _clearBox(CacheBoxes.calendar.name),
                    ),
                    _CacheItemTile(
                      icon: Icons.campaign_outlined,
                      title: isEn ? 'Campus Info & News' : '校園資訊與最新消息',
                      sizeText: _formatBytes(campusBytes),
                      canClear: campusBytes > 0,
                      onClear: () => _clearBox(CacheBoxes.campusInfo.name),
                    ),
                    _CacheItemTile(
                      icon: Icons.folder_outlined,
                      title: isEn ? 'Temporary Files' : '暫存檔案（圖片匯出等）',
                      sizeText: _formatBytes(_tempBytes),
                      canClear: _tempBytes > 0,
                      onClear: _clearTemp,
                    ),
                  ],
                ),

                // 不可個別清除的受保護資料
                SettingGroupCard(
                  title: isEn ? 'Protected Data (Read-Only)' : '受保護資料（無法個別刪除）',
                  children: [
                    ListTile(
                      leading: Icon(Icons.lock_outline_rounded, color: cs.onSurfaceVariant),
                      title: Text(isEn ? 'Credentials & Session' : '登入憑證與工作階段'),
                      subtitle: Text(
                        isEn
                            ? 'Encrypted storage · cleared on sign out'
                            : '系統加密儲存 · 僅於登出或重設時清除',
                      ),
                      trailing: Text(
                        isEn ? 'Protected' : '已加密',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.tune_rounded, color: cs.onSurfaceVariant),
                      title: Text(isEn ? 'Preferences & Reminders' : '偏好設定與提醒清單'),
                      subtitle: Text(
                        isEn
                            ? 'Theme, language, IRS monitor list'
                            : '主題、語言、上課提醒與 IRS 監控清單',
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
