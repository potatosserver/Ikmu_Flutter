// Material 3 Expressive (M3E) 可重用元件庫
// 包含：扇貝/餅乾頭像裁切器 (M3ScallopedAvatar)、分段式容器 (M3SegmentedContainer)、
// 連接式膠囊按鈕群組 (M3ConnectedButtonGroup)

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Material 3 Expressive 9 瓣柔和波浪扇貝形 (Scalloped / Cookie) 裁切器
class M3ScallopedClipper extends CustomClipper<Path> {
  const M3ScallopedClipper({
    this.lobes = 12,
    this.amplitudeRatio = 0.032,
  });

  final int lobes;
  final double amplitudeRatio;

  @override
  Path getClip(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2;
    final amplitude = baseRadius * amplitudeRatio;
    final meanRadius = baseRadius - amplitude;

    final path = Path();
    const steps = 180;
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * 2 * math.pi;
      final r = meanRadius + amplitude * math.cos(lobes * theta);
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant M3ScallopedClipper oldClipper) {
    return oldClipper.lobes != lobes ||
        oldClipper.amplitudeRatio != amplitudeRatio;
  }
}

/// M3 Expressive 扇貝形頭像容器（支援輕柔多瓣裁切與旋轉細黑框）
class M3ScallopedAvatar extends StatefulWidget {
  const M3ScallopedAvatar({
    super.key,
    required this.child,
    this.size = 64,
    this.backgroundColor,
    this.lobes = 12,
    this.amplitudeRatio = 0.028,
    this.rotateBorder = false,
    this.borderColor,
    this.borderWidth = 1.5,
  });

  final Widget child;
  final double size;
  final Color? backgroundColor;
  final int lobes;
  final double amplitudeRatio;
  final bool rotateBorder;
  final Color? borderColor;
  final double borderWidth;

  @override
  State<M3ScallopedAvatar> createState() => _M3ScallopedAvatarState();
}

class _M3ScallopedAvatarState extends State<M3ScallopedAvatar>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.rotateBorder) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 18),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final clipper = M3ScallopedClipper(
      lobes: widget.lobes,
      amplitudeRatio: widget.amplitudeRatio,
    );

    final avatar = ClipPath(
      clipper: clipper,
      child: Container(
        width: widget.size,
        height: widget.size,
        color: widget.backgroundColor ?? cs.primaryContainer,
        child: widget.child,
      ),
    );

    if (widget.borderColor == null && !widget.rotateBorder) {
      return avatar;
    }

    final strokeColor = widget.borderColor ?? cs.outline;
    final borderWidget = CustomPaint(
      size: Size(widget.size, widget.size),
      painter: _M3ScallopedBorderPainter(
        lobes: widget.lobes,
        amplitudeRatio: widget.amplitudeRatio,
        color: strokeColor,
        strokeWidth: widget.borderWidth,
      ),
    );

    if (_controller != null) {
      return AnimatedBuilder(
        animation: _controller!,
        builder: (context, child) {
          final angle = _controller!.value * 2 * math.pi;
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Transform.rotate(
              angle: angle,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipPath(
                    clipper: clipper,
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      color: widget.backgroundColor ?? cs.primaryContainer,
                      child: Transform.rotate(
                        angle: -angle,
                        child: Transform.scale(
                          scale: 1.04,
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                  if (widget.borderColor != null)
                    CustomPaint(
                      size: Size(widget.size, widget.size),
                      painter: _M3ScallopedBorderPainter(
                        lobes: widget.lobes,
                        amplitudeRatio: widget.amplitudeRatio,
                        color: widget.borderColor!,
                        strokeWidth: widget.borderWidth,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          avatar,
          borderWidget,
        ],
      ),
    );
  }
}

class _M3ScallopedBorderPainter extends CustomPainter {
  const _M3ScallopedBorderPainter({
    required this.lobes,
    required this.amplitudeRatio,
    required this.color,
    required this.strokeWidth,
  });

  final int lobes;
  final double amplitudeRatio;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = M3ScallopedClipper(
      lobes: lobes,
      amplitudeRatio: amplitudeRatio,
    ).getClip(size);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _M3ScallopedBorderPainter oldDelegate) =>
      oldDelegate.lobes != lobes ||
      oldDelegate.amplitudeRatio != amplitudeRatio ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// M3 Expressive 分段式清單容器（適用於 Dialog / BottomSheet / 設定頁）
class M3SegmentedContainer extends StatelessWidget {
  const M3SegmentedContainer({
    super.key,
    required this.children,
    this.backgroundColor,
    this.spacing = 2.5,
    this.outerRadius = 22,
    this.innerRadius = 6,
    this.expandIndex,
  });

  final List<Widget> children;
  final Color? backgroundColor;
  final double spacing;
  final double outerRadius;
  final double innerRadius;
  final int? expandIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bg = backgroundColor ??
        (isDark ? cs.surfaceContainer : cs.surfaceContainerLowest);

    return Column(
      mainAxisSize: expandIndex != null ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          if (expandIndex == i)
            Expanded(
              child: Material(
                color: bg,
                clipBehavior: Clip.antiAlias,
                borderRadius: _radiusFor(i, children.length),
                child: children[i],
              ),
            )
          else
            Material(
              color: bg,
              clipBehavior: Clip.antiAlias,
              borderRadius: _radiusFor(i, children.length),
              child: children[i],
            ),
          if (i < children.length - 1) SizedBox(height: spacing),
        ],
      ],
    );
  }

  BorderRadius _radiusFor(int index, int count) {
    if (count == 1) return BorderRadius.circular(outerRadius);
    if (index == 0) {
      return BorderRadius.vertical(
        top: Radius.circular(outerRadius),
        bottom: Radius.circular(innerRadius),
      );
    }
    if (index == count - 1) {
      return BorderRadius.vertical(
        top: Radius.circular(innerRadius),
        bottom: Radius.circular(outerRadius),
      );
    }
    return BorderRadius.circular(innerRadius);
  }
}

/// M3 Expressive 連接式按鈕群組項目
class M3ConnectedButtonItem<T> {
  const M3ConnectedButtonItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// M3 Expressive 動態可變字體文字（Variable Font Axis in Motion）
/// 依強調狀態平滑動畫調整字重 (wght) 與字寬 (wdth)
class M3ExpressiveText extends StatelessWidget {
  const M3ExpressiveText(
    this.text, {
    super.key,
    this.style,
    this.emphasized = false,
    this.baseWeight = 500,
    this.emphasizedWeight = 700,
    this.baseWidth = 96,
    this.emphasizedWidth = 106,
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final bool emphasized;
  final double baseWeight;
  final double emphasizedWeight;
  final double baseWidth;
  final double emphasizedWidth;
  final Duration duration;
  final Curve curve;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final targetT = emphasized ? 1.0 : 0.0;
    final effectiveStyle = style ?? Theme.of(context).textTheme.labelLarge;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: targetT),
      duration: duration,
      curve: curve,
      builder: (context, t, _) {
        final wght = baseWeight + (emphasizedWeight - baseWeight) * t;
        final wdth = baseWidth + (emphasizedWidth - baseWidth) * t;
        final opsz = effectiveStyle?.fontSize ?? 14;
        return Text(
          text,
          maxLines: maxLines,
          overflow: overflow,
          style: effectiveStyle?.copyWith(
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            fontVariations: [
              FontVariation.weight(wght),
              FontVariation.width(wdth),
              FontVariation.opticalSize(opsz),
            ],
          ),
        );
      },
    );
  }
}

/// M3 Expressive 連接式按鈕群組（選中項自動變形為全膠囊，未選中項維持 6px 內圓角）
class M3ConnectedButtonGroup<T> extends StatelessWidget {
  const M3ConnectedButtonGroup({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.spacing = 3,
  });

  final List<M3ConnectedButtonItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _buildButton(context, cs, items[i], i, items.length),
          if (i < items.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }

  Widget _buildButton(
    BuildContext context,
    ColorScheme cs,
    M3ConnectedButtonItem<T> item,
    int index,
    int count,
  ) {
    final isSelected = item.value == selectedValue;
    final radius = isSelected
        ? BorderRadius.circular(999)
        : BorderRadius.horizontal(
            left: Radius.circular(index == 0 ? 999 : 6),
            right: Radius.circular(index == count - 1 ? 999 : 6),
          );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: const Cubic(0.2, 0.0, 0.0, 1.0),
      decoration: BoxDecoration(
        color: isSelected ? cs.primary : cs.surfaceContainerHigh,
        borderRadius: radius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelected(item.value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.icon != null) ...[
                  Icon(
                    item.icon,
                    size: 18,
                    color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                ],
                M3ExpressiveText(
                  item.label,
                  emphasized: isSelected,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 輕量進場動畫（取代 flutter_animate，支援延遲、淡入、垂直位移與縮放）
class M3EntranceMotion extends StatefulWidget {
  const M3EntranceMotion({
    required this.child,
    super.key,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.slideY = 0.0,
    this.beginScale = 1.0,
    this.curve = const Cubic(0.2, 0.0, 0.0, 1.0),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double slideY;
  final double beginScale;
  final Curve curve;

  @override
  State<M3EntranceMotion> createState() => _M3EntranceMotionState();
}

class _M3EntranceMotionState extends State<M3EntranceMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _anim = CurvedAnimation(parent: _controller, curve: widget.curve);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final t = _anim.value;
        final scale = widget.beginScale + (1.0 - widget.beginScale) * t;
        final dy = widget.slideY * (1.0 - t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: FractionalTranslation(
            translation: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// 輕量呼吸縮放動畫（取代 flutter_animate repeat）
class M3PulseScale extends StatefulWidget {
  const M3PulseScale({
    required this.child,
    super.key,
    this.begin = 0.92,
    this.end = 1.08,
    this.duration = const Duration(milliseconds: 1600),
  });

  final Widget child;
  final double begin;
  final double end;
  final Duration duration;

  @override
  State<M3PulseScale> createState() => _M3PulseScaleState();
}

class _M3PulseScaleState extends State<M3PulseScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        final scale = widget.begin + (widget.end - widget.begin) * t;
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}
