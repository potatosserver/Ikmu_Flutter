import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/providers.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../../shared/widgets/setting_group_card.dart';

/// 外觀與主題個人化設定頁（深淺色模式 + 動態取色 / 精選 M3E 色票）
class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final themeMode = ref.watch(themeModeProvider);
    final seedKey = ref.watch(themeSeedKeyProvider);

    final paletteMeta = <(String key, String label, Color color)>[
      ('kmu_blue', isEn ? 'KMU Blue' : '高醫藍', const Color(0xFF0B57D0)),
      ('sage_green', isEn ? 'Sage' : '鼠尾草綠', const Color(0xFF2E6B4E)),
      ('warm_amber', isEn ? 'Amber' : '暖琥珀', const Color(0xFF9C5700)),
      ('lavender', isEn ? 'Lavender' : '薰衣草紫', const Color(0xFF6750A4)),
      ('rose', isEn ? 'Rose' : '玫瑰紅', const Color(0xFF9B4058)),
    ];

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(isEn ? 'Appearance' : '外觀與主題'),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 48),
        children: [
          // 即時預覽卡
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.palette_rounded,
                        color: cs.onPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Live Preview' : '即時主題預覽',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            seedKey == 'dynamic'
                                ? (isEn
                                    ? 'Material You Dynamic Color'
                                    : 'Material You 桌布動態取色')
                                : (isEn ? 'Custom Seed Palette' : '自訂 M3E 色票'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () {},
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(isEn ? 'Sample' : '範例按鈕'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          isEn ? 'Primary Surface' : '主要卡片底色',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: cs.tertiaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        isEn ? 'Accent' : '強調色',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 深淺色模式
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              isEn ? 'Theme Mode' : '深淺色模式',
              style: theme.textTheme.titleSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          M3ConnectedButtonGroup<ThemeMode>(
            items: [
              M3ConnectedButtonItem<ThemeMode>(
                value: ThemeMode.system,
                label: isEn ? 'System' : '跟隨系統',
                icon: Icons.brightness_auto_rounded,
              ),
              M3ConnectedButtonItem<ThemeMode>(
                value: ThemeMode.light,
                label: isEn ? 'Light' : '淺色',
                icon: Icons.light_mode_rounded,
              ),
              M3ConnectedButtonItem<ThemeMode>(
                value: ThemeMode.dark,
                label: isEn ? 'Dark' : '深色',
                icon: Icons.dark_mode_rounded,
              ),
            ],
            selectedValue: themeMode,
            onSelected: (mode) =>
                ref.read(themeModeProvider.notifier).setThemeMode(mode),
          ),

          const SizedBox(height: 20),

          // 色彩來源
          SettingGroupCard(
            title: isEn ? 'Color Palette' : '色彩主題',
            children: [
              SwitchListTile(
                secondary: Icon(
                  Icons.wallpaper_rounded,
                  color: cs.onSurfaceVariant,
                ),
                title: Text(
                  isEn ? 'Wallpaper Dynamic Color' : '桌布動態取色（Android 12+）',
                ),
                subtitle: Text(
                  isEn
                      ? 'Automatically match your system wallpaper'
                      : '自動擷取系統桌布色彩作為主題色',
                ),
                value: seedKey == 'dynamic',
                onChanged: (enabled) {
                  ref
                      .read(themeSeedKeyProvider.notifier)
                      .setSeedKey(enabled ? 'dynamic' : 'kmu_blue');
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Preset Palettes' : '精選 M3E 色票',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: paletteMeta.map((item) {
                        final isSelected = seedKey == item.$1;
                        return GestureDetector(
                          onTap: () => ref
                              .read(themeSeedKeyProvider.notifier)
                              .setSeedKey(item.$1),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: item.$3,
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: cs.onSurface,
                                          width: 2.5,
                                        )
                                      : null,
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.$2,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isSelected
                                      ? cs.primary
                                      : cs.onSurfaceVariant,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
