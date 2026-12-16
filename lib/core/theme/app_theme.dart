// Material 3 主題系統
// 支援 Light/Dark 模式、動態色彩 (Material You)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 當 rootNavigator 上有覆蓋頁面（如信件內文、寫信頁、內建瀏覽器或彈窗）時為 true，
/// 讓內層 ShellRoute 的路由暫時不參與 Android 預測返回手勢，避免一次手勢同時 pop 兩層。
final ValueNotifier<bool> rootNavigatorCoveredNotifier = ValueNotifier<bool>(
  false,
);

class _SafePredictiveBackPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SafePredictiveBackPageTransitionsBuilder();

  static const _delegate = PredictiveBackPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isRootRoute =
        route.navigator == Navigator.of(context, rootNavigator: true);
    if (isRootRoute) {
      return _delegate.buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return _delegate.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      ValueListenableBuilder<bool>(
        valueListenable: rootNavigatorCoveredNotifier,
        builder: (context, covered, c) => PopScope(
          canPop: !covered,
          child: c!,
        ),
        child: child,
      ),
    );
  }
}

/// 應用主題配置
class AppTheme {
  AppTheme._();

  // ===========================================
  // 色彩定義 (Material 3 Expressive HCT 動態色盤引擎)
  // ===========================================

  /// 主品牌種子色 - Google Blue（對齊 Pixel / Google 原生應用質感）
  static const Color _seedColor = Color(0xFF0B57D0);

  // ===========================================
  // Light ColorScheme (Pixel M3)
  // ===========================================

  static final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: Brightness.light,
    dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
  ).copyWith(
    surface: const Color(0xFFF8FAFD),
    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: const Color(0xFFF0F4F9),
    surfaceContainer: const Color(0xFFE9EEF6),
    surfaceContainerHigh: const Color(0xFFE1E6EF),
    surfaceContainerHighest: const Color(0xFFD8DEE8),
    primary: const Color(0xFF0B57D0),
    primaryContainer: const Color(0xFFD3E3FD),
    onPrimaryContainer: const Color(0xFF041E49),
    tertiary: const Color(0xFF146C2E),
    tertiaryContainer: const Color(0xFFC4EED0),
    onTertiaryContainer: const Color(0xFF072711),
  );

  // ===========================================
  // Dark ColorScheme (Pixel M3)
  // ===========================================

  static final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: Brightness.dark,
    dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
  ).copyWith(
    // 深邃通透的 M3 深色表面階梯（消除預設灰霧感，拉開分段卡片層次）
    surface: const Color(0xFF0B0E14),
    surfaceContainerLowest: const Color(0xFF07090D),
    surfaceContainerLow: const Color(0xFF12161F),
    surfaceContainer: const Color(0xFF181D28),
    surfaceContainerHigh: const Color(0xFF212736),
    surfaceContainerHighest: const Color(0xFF2B3345),
    onSurface: const Color(0xFFECEFF6),
    onSurfaceVariant: const Color(0xFFB4BCD0),
    outlineVariant: const Color(0xFF333B4D),
    // 清晰飽滿的主色與語意色對比
    primary: const Color(0xFFA8C7FA),
    onPrimary: const Color(0xFF062E6F),
    primaryContainer: const Color(0xFF1F3A68),
    onPrimaryContainer: const Color(0xFFD3E3FD),
    secondaryContainer: const Color(0xFF26334D),
    onSecondaryContainer: const Color(0xFFD6E2FF),
    tertiary: const Color(0xFF6DD58C),
    tertiaryContainer: const Color(0xFF0F5223),
    onTertiaryContainer: const Color(0xFFC4EED0),
  );

  // ===========================================
  // 文字主題（均衡 Material 3 相對比例與中英混排行高）
  // ===========================================

  static TextTheme _textTheme(TextTheme base) {
    return base.apply(
      fontFamily: 'Roboto',
      fontFamilyFallback: const ['Noto Sans CJK TC', 'Noto Sans TC', 'sans-serif'],
    ).copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 44,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        fontVariations: const [
          FontVariation.weight(700),
          FontVariation.width(106),
          FontVariation.opticalSize(44),
        ],
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontSize: 36,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        fontVariations: const [
          FontVariation.weight(700),
          FontVariation.width(105),
          FontVariation.opticalSize(36),
        ],
      ),
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 30,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        fontVariations: const [
          FontVariation.weight(700),
          FontVariation.width(104),
          FontVariation.opticalSize(30),
        ],
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 28,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        fontVariations: const [
          FontVariation.weight(700),
          FontVariation.width(104),
          FontVariation.opticalSize(28),
        ],
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 24,
        height: 1.28,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        fontVariations: const [
          FontVariation.weight(700),
          FontVariation.width(103),
          FontVariation.opticalSize(24),
        ],
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 20,
        height: 1.32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontVariations: const [
          FontVariation.weight(650),
          FontVariation.width(102),
          FontVariation.opticalSize(20),
        ],
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 19,
        height: 1.32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontVariations: const [
          FontVariation.weight(650),
          FontVariation.width(102),
          FontVariation.opticalSize(19),
        ],
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.38,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        fontVariations: const [
          FontVariation.weight(600),
          FontVariation.width(100),
          FontVariation.opticalSize(16),
        ],
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        height: 1.38,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        fontVariations: const [
          FontVariation.weight(600),
          FontVariation.width(100),
          FontVariation.opticalSize(14),
        ],
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 15,
        height: 1.48,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        fontVariations: const [
          FontVariation.weight(400),
          FontVariation.width(100),
          FontVariation.opticalSize(15),
        ],
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.48,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        fontVariations: const [
          FontVariation.weight(400),
          FontVariation.width(100),
          FontVariation.opticalSize(14),
        ],
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.42,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        fontVariations: const [
          FontVariation.weight(400),
          FontVariation.width(100),
          FontVariation.opticalSize(12.5),
        ],
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        fontVariations: const [
          FontVariation.weight(600),
          FontVariation.width(102),
          FontVariation.opticalSize(14),
        ],
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
        fontVariations: const [
          FontVariation.weight(600),
          FontVariation.width(102),
          FontVariation.opticalSize(12),
        ],
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        fontVariations: const [
          FontVariation.weight(500),
          FontVariation.width(100),
          FontVariation.opticalSize(11),
        ],
      ),
    );
  }

  // ===========================================
  // 建立 ThemeData
  // ===========================================

  /// 建立 Light Theme
  static ThemeData light({
    ColorScheme? colorScheme,
    Color? seedColor,
    TextTheme? textTheme,
    bool useMaterial3 = true,
  }) {
    final scheme = colorScheme ??
        (seedColor != null
            ? ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.light,
                dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
              )
            : _lightColorScheme);
    final baseTextTheme = ThemeData.light(useMaterial3: useMaterial3).textTheme;
    final tt = textTheme ?? _textTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: useMaterial3,
      colorScheme: scheme,
      textTheme: tt,
      scaffoldBackgroundColor: scheme.surfaceContainerLow,
      canvasColor: scheme.surfaceContainerLow,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SafePredictiveBackPageTransitionsBuilder(),
        },
      ),

      // AppBar (M3 規範：靠左對齊大標題、平面無色偏)
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        backgroundColor: scheme.surfaceContainerLow,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surfaceContainer,
        titleTextStyle: tt.titleLarge?.copyWith(
          fontSize: 22,
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),

      // Card (M3 Expressive 無框 Tonal 卡片：24px 圓角、純色階對比)
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // ElevatedButton (M3 規範：surfaceContainerLow + primary 文字 + Stadium 膠囊圓角)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 1,
          shadowColor: scheme.shadow.withValues(alpha: 0.15),
          surfaceTintColor: Colors.transparent,
          backgroundColor: scheme.surfaceContainerLow,
          foregroundColor: scheme.primary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // FilledButton (M3 規範：Stadium 膠囊圓角)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // OutlinedButton (M3 規範：1px outline 邊框 + Stadium 膠囊圓角)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // TextButton (M3 規範：Stadium 膠囊圓角)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // IconButton
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          backgroundColor: Colors.transparent,
          padding: const EdgeInsets.all(12),
        ),
      ),

      // Chip (M3 Expressive 無框膠囊 Tonal Chip)
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        disabledColor: scheme.onSurface.withValues(alpha: 0.12),
        selectedColor: scheme.secondaryContainer,
        secondarySelectedColor: scheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        labelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.onSecondaryContainer,
        brightness: Brightness.light,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),

      // SearchBar (M3 規範：Stadium 膠囊 + surfaceContainerHigh + 0 陰影)
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
        textStyle: WidgetStatePropertyAll(tt.bodyLarge?.copyWith(color: scheme.onSurface)),
        hintStyle: WidgetStatePropertyAll(
          tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),

      // InputDecoration (TextField)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        labelStyle: tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
        errorStyle: tt.bodySmall?.copyWith(color: scheme.error),
        floatingLabelStyle: tt.bodyMedium?.copyWith(color: scheme.primary),
      ),

      // Dialog (M3 28px 大圓角 + surfaceContainerHigh)
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        titleTextStyle: tt.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: tt.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),

      // BottomSheet (M3 28px 頂部圓角 + 拖曳把手)
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.35),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // NavigationBar (M3 官方規範：secondaryContainer 膠囊指示器)
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tt.labelSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            );
          }
          return tt.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onSecondaryContainer, size: 24);
          }
          return IconThemeData(color: scheme.onSurfaceVariant, size: 24);
        }),
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w400),
        dividerColor: scheme.outlineVariant,
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: Colors.transparent,
        selectedTileColor: scheme.primaryContainer,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: tt.titleMedium?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: tt.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        leadingAndTrailingTextStyle: tt.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
        indent: 16,
        endIndent: 16,
      ),

      // SnackBar (M3 浮動高對比)
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: tt.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 3,
      ),

      // ProgressIndicator (M3 圓角端點與柔和軌道)
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer.withValues(alpha: 0.6),
        circularTrackColor: scheme.primaryContainer.withValues(alpha: 0.5),
        strokeCap: StrokeCap.round,
        borderRadius: BorderRadius.circular(999),
      ),

      // FloatingActionButton
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 3,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // SegmentedButton (M3 規範：Stadium 膠囊、1px outline、secondaryContainer 選中)
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.secondaryContainer;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onSecondaryContainer;
            }
            return scheme.onSurface;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline, width: 1)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(
            tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),

      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: tt.bodySmall?.copyWith(color: scheme.onInverseSurface),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        waitDuration: const Duration(milliseconds: 500),
      ),

      // Drawer (M3 規範：surfaceContainerLow + 16px 右圓角)
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(16)),
        ),
      ),

      // ExpansionTile (M3 Expressive 無框 Tonal 容器)
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        collapsedBackgroundColor: scheme.surfaceContainerLowest,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        collapsedIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // Slider (M3 Expressive 粗軌道 + 清晰圓形/條狀滑塊)
      sliderTheme: SliderThemeData(
        trackHeight: 8,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),

      // Switch (M3 官方規範)
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return scheme.outline;
        }),
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Icon(Icons.check_rounded, size: 16, color: scheme.primary);
          }
          return null;
        }),
      ),

      // PopupMenu (M3 規範：surfaceContainer + elevation 3)
      popupMenuTheme: PopupMenuThemeData(
        elevation: 3,
        shadowColor: scheme.shadow.withValues(alpha: 0.15),
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: tt.bodyLarge?.copyWith(color: scheme.onSurface),
      ),

      // TimePicker (M3 規範：surfaceContainerHigh + 28px 圓角)
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        hourMinuteTextColor: scheme.onSurface,
        hourMinuteColor: scheme.surfaceContainerHighest,
        dayPeriodTextColor: scheme.onSurfaceVariant,
        dayPeriodColor: scheme.surfaceContainerHighest,
        dialHandColor: scheme.primary,
        dialBackgroundColor: scheme.surfaceContainerHighest,
        entryModeIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),

      // DatePicker (M3 規範：surfaceContainerHigh + 28px 圓角)
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        headerBackgroundColor: scheme.surfaceContainerHigh,
        headerForegroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        dayStyle: tt.bodyLarge?.copyWith(color: scheme.onSurface),
        yearStyle: tt.bodyLarge?.copyWith(color: scheme.onSurface),
        rangePickerHeaderBackgroundColor: scheme.primaryContainer,
        rangePickerHeaderForegroundColor: scheme.onPrimaryContainer,
        rangePickerHeaderHeadlineStyle: tt.titleMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// 建立 Dark Theme
  static ThemeData dark({
    ColorScheme? colorScheme,
    Color? seedColor,
    TextTheme? textTheme,
    bool useMaterial3 = true,
  }) {
    final scheme = colorScheme ??
        (seedColor != null
            ? ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.dark,
                dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
              ).copyWith(
                surface: const Color(0xFF0B0E14),
                surfaceContainerLowest: const Color(0xFF07090D),
                surfaceContainerLow: const Color(0xFF12161F),
                surfaceContainer: const Color(0xFF181D28),
                surfaceContainerHigh: const Color(0xFF212736),
                surfaceContainerHighest: const Color(0xFF2B3345),
              )
            : _darkColorScheme);
    final baseTextTheme = ThemeData.dark(useMaterial3: useMaterial3).textTheme;
    final tt = textTheme ?? _textTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: useMaterial3,
      colorScheme: scheme,
      textTheme: tt,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SafePredictiveBackPageTransitionsBuilder(),
        },
      ),

      // AppBar (M3 深色規範：靠左對齊大標題、平面無色偏)
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surfaceContainer,
        titleTextStyle: tt.titleLarge?.copyWith(
          fontSize: 22,
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // Card (M3 Expressive 深色無框 Tonal 卡片：24px 圓角)
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // ElevatedButton (M3 深色規範)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 1,
          shadowColor: scheme.shadow.withValues(alpha: 0.25),
          surfaceTintColor: Colors.transparent,
          backgroundColor: scheme.surfaceContainerLow,
          foregroundColor: scheme.primary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // FilledButton (M3 深色規範：Stadium 膠囊圓角)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // OutlinedButton (M3 深色規範：1px outline + Stadium 膠囊圓角)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // TextButton (M3 深色規範：Stadium 膠囊圓角)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // IconButton
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          backgroundColor: Colors.transparent,
          padding: const EdgeInsets.all(12),
        ),
      ),

      // Chip (M3 Expressive 深色無框膠囊 Tonal Chip)
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        disabledColor: scheme.onSurface.withValues(alpha: 0.12),
        selectedColor: scheme.secondaryContainer,
        secondarySelectedColor: scheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        labelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.onSecondaryContainer,
        brightness: Brightness.dark,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),

      // SearchBar (M3 深色規範：Stadium 膠囊 + surfaceContainerHigh)
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
        textStyle: WidgetStatePropertyAll(tt.bodyLarge?.copyWith(color: scheme.onSurface)),
        hintStyle: WidgetStatePropertyAll(
          tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),

      // InputDecoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        labelStyle: tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
        errorStyle: tt.bodySmall?.copyWith(color: scheme.error),
        floatingLabelStyle: tt.bodyMedium?.copyWith(color: scheme.primary),
      ),

      // Dialog (M3 深色 28px 大圓角)
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        titleTextStyle: tt.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: tt.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),

      // BottomSheet (M3 深色 28px 頂部圓角 + 拖曳把手)
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.35),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // NavigationBar (M3 深色官方規範：secondaryContainer 膠囊指示器)
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tt.labelSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            );
          }
          return tt.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onSecondaryContainer, size: 24);
          }
          return IconThemeData(color: scheme.onSurfaceVariant, size: 24);
        }),
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w400),
        dividerColor: scheme.outlineVariant,
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: Colors.transparent,
        selectedTileColor: scheme.primaryContainer,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: tt.titleMedium?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: tt.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        leadingAndTrailingTextStyle: tt.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
        indent: 16,
        endIndent: 16,
      ),

      // SnackBar (M3 浮動高對比)
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: tt.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 3,
      ),

      // ProgressIndicator (M3 圓角端點與柔和軌道)
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer.withValues(alpha: 0.6),
        circularTrackColor: scheme.primaryContainer.withValues(alpha: 0.5),
        strokeCap: StrokeCap.round,
        borderRadius: BorderRadius.circular(999),
      ),

      // FloatingActionButton
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 3,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // SegmentedButton (M3 規範：Stadium 膠囊、1px outline、secondaryContainer 選中)
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.secondaryContainer;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onSecondaryContainer;
            }
            return scheme.onSurface;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline, width: 1)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(
            tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),

      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: tt.bodySmall?.copyWith(color: scheme.onInverseSurface),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        waitDuration: const Duration(milliseconds: 500),
      ),

      // Drawer (M3 規範：surfaceContainerLow + 16px 右圓角)
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(16)),
        ),
      ),

      // ExpansionTile (M3 Expressive 無框 Tonal 容器)
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        collapsedBackgroundColor: scheme.surfaceContainerLowest,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        collapsedIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // Slider (M3 Expressive 粗軌道 + 清晰圓形/條狀滑塊)
      sliderTheme: SliderThemeData(
        trackHeight: 8,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),

      // Switch (M3 官方規範)
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return scheme.outline;
        }),
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Icon(Icons.check_rounded, size: 16, color: scheme.primary);
          }
          return null;
        }),
      ),

      // PopupMenu (M3 規範：surfaceContainer + elevation 3)
      popupMenuTheme: PopupMenuThemeData(
        elevation: 3,
        shadowColor: scheme.shadow.withValues(alpha: 0.15),
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: tt.bodyLarge?.copyWith(color: scheme.onSurface),
      ),

      // TimePicker (M3 規範：surfaceContainerHigh + 28px 圓角)
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        hourMinuteTextColor: scheme.onSurface,
        hourMinuteColor: scheme.surfaceContainerHighest,
        dayPeriodTextColor: scheme.onSurfaceVariant,
        dayPeriodColor: scheme.surfaceContainerHighest,
        dialHandColor: scheme.primary,
        dialBackgroundColor: scheme.surfaceContainerHighest,
        entryModeIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),

      // DatePicker (M3 規範：surfaceContainerHigh + 28px 圓角)
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        headerBackgroundColor: scheme.surfaceContainerHigh,
        headerForegroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        dayStyle: tt.bodyLarge?.copyWith(color: scheme.onSurface),
        yearStyle: tt.bodyLarge?.copyWith(color: scheme.onSurface),
        rangePickerHeaderBackgroundColor: scheme.primaryContainer,
        rangePickerHeaderForegroundColor: scheme.onPrimaryContainer,
        rangePickerHeaderHeadlineStyle: tt.titleMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}