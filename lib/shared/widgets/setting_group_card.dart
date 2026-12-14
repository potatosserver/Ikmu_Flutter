// Material 3 Expressive (M3E) 分段式分組卡片
// 首尾項目大圓角 (22px)、中間項目小圓角 (6px)，以 2.5px 間距取代傳統分隔線

import 'package:flutter/material.dart';

class SettingGroupCard extends StatelessWidget {
  const SettingGroupCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final itemColor = isDark ? cs.surfaceContainer : cs.surfaceContainerLowest;

    // 過濾掉傳統 Divider，改以分段圓角與間距呈現 M3 Expressive 層次
    final items = children.where((w) => w is! Divider).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: cs.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (int i = 0; i < items.length; i++) ...[
          Material(
            color: itemColor,
            clipBehavior: Clip.antiAlias,
            borderRadius: _segmentBorderRadius(i, items.length),
            child: items[i],
          ),
          if (i < items.length - 1) const SizedBox(height: 2.5),
        ],
      ],
    );
  }

  static BorderRadius _segmentBorderRadius(int index, int count) {
    if (count == 1) return BorderRadius.circular(22);
    if (index == 0) {
      return const BorderRadius.vertical(
        top: Radius.circular(22),
        bottom: Radius.circular(6),
      );
    }
    if (index == count - 1) {
      return const BorderRadius.vertical(
        top: Radius.circular(6),
        bottom: Radius.circular(22),
      );
    }
    return BorderRadius.circular(6);
  }
}
