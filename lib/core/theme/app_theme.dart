// Material 3 主題系統
// 支援 Light/Dark 模式、動態色彩 (Material You)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 應用主題配置
class AppTheme {
  AppTheme._();

  // ===========================================
  // 色彩定義 (符合 Material 3 規範，高醫海藍 × 醫療翠綠 × 沉穩灰藍階層)
  // ===========================================

  /// 主品牌色 - KMU 深海藍（與校徽主色協調、高對比）
  static const Color _primaryBlue = Color(0xFF1565C0);
  static const Color _primaryBlueContainer = Color(0xFFD6E7FF);
  static const Color _onPrimaryBlue = Color(0xFFFFFFFF);
  static const Color _onPrimaryBlueContainer = Color(0xFF001C3A);

  /// 次要品牌色 - 沉穩藍灰（讓主按鈕與次要篩選元件有明確主次層次）
  static const Color _secondarySlate = Color(0xFF526072);
  static const Color _secondaryContainer = Color(0xFFD9E3F1);
  static const Color _onSecondaryContainer = Color(0xFF101D2B);

  /// 第三品牌色 - 溫潤醫療翠綠（取代刺眼螢光綠，符合 WCAG AA 對比）
  static const Color _tertiaryEmerald = Color(0xFF1B7F5C);
  static const Color _tertiaryContainer = Color(0xFFC6F1DE);
  static const Color _onTertiaryContainer = Color(0xFF002116);

  /// 錯誤色
  static const Color _errorRed = Color(0xFFBA1A1A);
  static const Color _errorContainer = Color(0xFFFFDAD6);

  // ===========================================
  // Light ColorScheme
  // ===========================================

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,

    // Primary
    primary: _primaryBlue,
    onPrimary: _onPrimaryBlue,
    primaryContainer: _primaryBlueContainer,
    onPrimaryContainer: _onPrimaryBlueContainer,

    // Secondary
    secondary: _secondarySlate,
    onSecondary: _onPrimaryBlue,
    secondaryContainer: _secondaryContainer,
    onSecondaryContainer: _onSecondaryContainer,

    // Tertiary
    tertiary: _tertiaryEmerald,
    onTertiary: _onPrimaryBlue,
    tertiaryContainer: _tertiaryContainer,
    onTertiaryContainer: _onTertiaryContainer,

    // Error
    error: _errorRed,
    onError: _onPrimaryBlue,
    errorContainer: _errorContainer,
    onErrorContainer: Color(0xFF410002),

    // Surface (Material 3 清爽冷灰 Tonal Surface 階層)
    surface: Color(0xFFF7F9FC),
    onSurface: Color(0xFF181C20),
    surfaceContainerHighest: Color(0xFFDCE3ED),
    surfaceContainerHigh: Color(0xFFE4EAF2),
    surfaceContainer: Color(0xFFEBF0F6),
    surfaceContainerLow: Color(0xFFF1F4F9),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    onSurfaceVariant: Color(0xFF444A54),

    // Outline
    outline: Color(0xFF727882),
    outlineVariant: Color(0xFFC5CCD6),

    // Shadow / Scrim
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2D3136),
    onInverseSurface: Color(0xFFF0F2F5),
    inversePrimary: Color(0xFF9CC7FF),

    // Surface Tint
    surfaceTint: _primaryBlue,
  );

  // ===========================================
  // Dark ColorScheme
  // ===========================================

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,

    // Primary
    primary: Color(0xFF9CC7FF),
    onPrimary: Color(0xFF00325E),
    primaryContainer: Color(0xFF00498C),
    onPrimaryContainer: Color(0xFFD6E7FF),

    // Secondary
    secondary: Color(0xFFBAC7DB),
    onSecondary: Color(0xFF243242),
    secondaryContainer: Color(0xFF3B4859),
    onSecondaryContainer: Color(0xFFD9E3F1),

    // Tertiary
    tertiary: Color(0xFF7ADBB6),
    onTertiary: Color(0xFF003827),
    tertiaryContainer: Color(0xFF0A523A),
    onTertiaryContainer: Color(0xFFC6F1DE),

    // Error
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),

    // Surface (Material 3 深色冷灰 Tonal Surface 階層)
    surface: Color(0xFF0F1216),
    onSurface: Color(0xFFE3E7EE),
    surfaceContainerHighest: Color(0xFF303742),
    surfaceContainerHigh: Color(0xFF252B34),
    surfaceContainer: Color(0xFF1C2128),
    surfaceContainerLow: Color(0xFF171B21),
    surfaceContainerLowest: Color(0xFF0A0D10),
    onSurfaceVariant: Color(0xFFBFC6D1),

    // Outline
    outline: Color(0xFF8A919C),
    outlineVariant: Color(0xFF424852),

    // Shadow / Scrim
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE3E7EE),
    onInverseSurface: Color(0xFF2D3136),
    inversePrimary: _primaryBlue,

    // Surface Tint
    surfaceTint: Color(0xFF9CC7FF),
  );

  // ===========================================
  // 文字主題（均衡 Material 3 相對比例與中英混排行高）
  // ===========================================

  static TextTheme _textTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 44,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontSize: 36,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 30,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 28,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 24,
        height: 1.28,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 20,
        height: 1.32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 19,
        height: 1.32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.38,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        height: 1.38,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 15,
        height: 1.48,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.48,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.42,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
    );
  }

  // ===========================================
  // 建立 ThemeData
  // ===========================================

  /// 建立 Light Theme
  static ThemeData light({
    ColorScheme? colorScheme,
    TextTheme? textTheme,
    bool useMaterial3 = true,
  }) {
    final scheme = colorScheme ?? _lightColorScheme;
    final baseTextTheme = ThemeData.light(useMaterial3: useMaterial3).textTheme;
    final tt = textTheme ?? _textTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: useMaterial3,
      colorScheme: scheme,
      textTheme: tt,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,

      // AppBar (M3 平面無色偏 + 捲動輕微層次)
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: true,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: tt.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),

      // Card (M3 Outlined/Tonal 卡片：16px 圓角、0 陰影)
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
            width: 1,
          ),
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

      // Chip (M3 規範：8px 圓角、secondaryContainer 選中底色)
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        disabledColor: scheme.onSurface.withValues(alpha: 0.12),
        selectedColor: scheme.secondaryContainer,
        secondarySelectedColor: scheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.onSecondaryContainer,
        brightness: Brightness.light,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: scheme.outlineVariant),
        ),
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

      // NavigationBar (M3 Tonal 容器 + Stadium 膠囊指示器)
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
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
            return IconThemeData(color: scheme.onPrimaryContainer, size: 24);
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

      // ExpansionTile
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        collapsedBackgroundColor: scheme.surfaceContainerLowest,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        collapsedIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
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
    TextTheme? textTheme,
    bool useMaterial3 = true,
  }) {
    final scheme = colorScheme ?? _darkColorScheme;
    final baseTextTheme = ThemeData.dark(useMaterial3: useMaterial3).textTheme;
    final tt = textTheme ?? _textTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: useMaterial3,
      colorScheme: scheme,
      textTheme: tt,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,

      // AppBar (M3 深色平面無色偏)
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: true,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: tt.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // Card (M3 深色 Outlined/Tonal 卡片：16px 圓角、0 陰影)
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
            width: 1,
          ),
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

      // Chip (M3 深色規範：8px 圓角、secondaryContainer 選中底色)
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        disabledColor: scheme.onSurface.withValues(alpha: 0.12),
        selectedColor: scheme.secondaryContainer,
        secondarySelectedColor: scheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: tt.labelLarge?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: scheme.onSecondaryContainer,
        brightness: Brightness.dark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: scheme.outlineVariant),
        ),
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

      // NavigationBar (M3 深色 Tonal 容器 + Stadium 膠囊指示器)
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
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
            return IconThemeData(color: scheme.onPrimaryContainer, size: 24);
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

      // ExpansionTile
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        collapsedBackgroundColor: scheme.surfaceContainerLowest,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
        collapsedIconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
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