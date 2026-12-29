// 主畫面
// 顯示使用者名稱、學號、高雄天氣 (預留介面)
//
// 待整合:
// - 真實天氣 API (OpenWeatherMap / CWB / 其他)
// - 使用者個人資料從 AuthController 取得

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../campus_info/pages/qr_scanner_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core.dart';
import '../../../core/auth/review_demo_account.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../../mail/providers/mail_providers.dart';
import '../widgets/digital_student_id_dialog.dart';

DateTime? _homeLastBackPressedAt;

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (userName, userId) = ref.watch(
      authControllerProvider.select(
        (s) => (
          s.userProfile?.userName,
          ReviewDemoAccount.displayStudentId(s.userId, s.userProfile),
        ),
      ),
    );

    final isWide = context.isWideAspect;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final now = DateTime.now();
        if (_homeLastBackPressedAt == null ||
            now.difference(_homeLastBackPressedAt!) >
                const Duration(seconds: 2)) {
          _homeLastBackPressedAt = now;
          final messenger = ScaffoldMessenger.of(context);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.pressBackAgainToExit),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => Future.wait<void>([
            ref.read(weatherProvider.notifier).fetchWeather(),
            ref.read(mailProvider.notifier).prefetchUnreadCount(force: true),
          ]),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // M3 Expressive 頂部標題列（靠左大標題 + 右側掃描與扇貝頭像按鈕）
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.navHome,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: AppLocalizations.of(context).l10nAuto_873d75c7,
                      onPressed: () => Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const QrScannerPage(),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: AppLocalizations.of(context).l10nAuto_15728c7c,
                      child: Semantics(
                        button: true,
                        label: AppLocalizations.of(context).l10nAuto_15728c7c,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            final auth = ref.read(authControllerProvider);
                            final effectiveId = ReviewDemoAccount.displayStudentId(
                              auth.userId,
                              auth.userProfile,
                            );
                            if (effectiveId.isEmpty) return;
                            showDigitalStudentIdDialog(
                              context,
                              userId: effectiveId,
                              password: auth.password ?? '',
                              userName: auth.userProfile?.userName ?? '',
                              deptName: auth.userProfile?.deptName ?? '',
                              grade: auth.userProfile?.grade ?? '',
                              isEn: isEn,
                            );
                          },
                          child: M3ScallopedAvatar(
                            size: 40,
                            backgroundColor: cs.primaryContainer,
                            child: Icon(
                              Icons.qr_code_2_rounded,
                              size: 20,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 寬螢幕 (長寬比 >= 1.05)：歡迎卡與天氣卡並排顯示；直向則上下堆疊
              if (isWide)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _WelcomeSection(
                          userName: userName ?? '',
                          userId: userId,
                          expandHeight: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(child: _WeatherCard(expandHeight: true)),
                    ],
                  ),
                )
              else ...[
                _WelcomeSection(
                  userName: userName ?? l10n.homeGuestUser,
                  userId: userId,
                ),
                const SizedBox(height: 12),
                const _WeatherCard(),
              ],
              const SizedBox(height: 14),

              // 快速功能入口（寬螢幕 6 個一字排開，直向 3x2）
              _QuickActions(),
            ],
          ),
        ),
        ),
      ),
    ),
    );
  }
}

/// 歡迎區塊（整合今日「上課中／下一堂課」即時狀態）
class _WelcomeSection extends ConsumerWidget {
  const _WelcomeSection({
    required this.userName,
    required this.userId,
    this.expandHeight = false,
  });

  final String userName;
  final String userId;
  final bool expandHeight;

  int? _toMinutes(String raw) {
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw.trim());
    if (m == null) return null;
    final h = int.tryParse(m.group(1)!);
    final min = int.tryParse(m.group(2)!);
    if (h == null || min == null) return null;
    return h * 60 + min;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final isEn = locale.languageCode == 'en';

    // 計算今日上課中／下一堂課
    final courses = ref.watch(scheduleProvider.select((s) => s.courses));
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    Course? active;
    int activeEnd = 0;
    Course? next;
    int nextStart = 99999;

    for (final c in courses) {
      if (!c.hasScheduledTime || c.weekday != now.weekday) continue;
      final s = _toMinutes(c.startTime);
      final e = _toMinutes(c.endTime);
      if (s == null || e == null) continue;
      if (nowMin >= s && nowMin < e) {
        active = c;
        activeEnd = e;
        break;
      }
      if (s > nowMin && s < nextStart) {
        next = c;
        nextStart = s;
      }
    }

    final target = active ?? next;
    final isInClass = active != null;

    final welcomeHeader = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: expandHeight ? 24 : 16,
        vertical: expandHeight ? 20 : 14,
      ),
      child: Row(
        children: [
          M3ScallopedAvatar(
            size: expandHeight ? 72 : 48,
            backgroundColor: cs.primaryContainer,
            child: Icon(
              Icons.person_rounded,
              size: expandHeight ? 36 : 24,
              color: cs.onPrimaryContainer,
            ),
          ),
          SizedBox(width: expandHeight ? 20 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: expandHeight
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Text(
                  l10n.homeWelcomeBack(userName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (expandHeight
                          ? theme.textTheme.headlineSmall
                          : theme.textTheme.titleMedium)
                      ?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: expandHeight ? 6 : 2),
                Text(
                  l10n.homeStudentId(userId),
                  style: (expandHeight
                          ? theme.textTheme.bodyLarge
                          : theme.textTheme.bodySmall)
                      ?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return M3SegmentedContainer(
      outerRadius: 24,
      innerRadius: 6,
      spacing: 3,
      expandIndex: expandHeight ? 0 : null,
      children: [
        welcomeHeader,
        if (target != null)
          _buildIntegratedClassBanner(
            context: context,
            target: target,
            isInClass: isInClass,
            diffMin: isInClass ? (activeEnd - nowMin) : (nextStart - nowMin),
            locale: locale,
            isEn: isEn,
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: expandHeight ? 88 : 54),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: expandHeight ? 24 : 20,
                  vertical: expandHeight ? 22 : 16,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.appSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIntegratedClassBanner({
    required BuildContext context,
    required Course target,
    required bool isInClass,
    required int diffMin,
    required Locale locale,
    required bool isEn,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final badgeText = isInClass
        ? (AppLocalizations.of(context).l10nAuto_87540dff(diffMin))
        : (diffMin <= 90
            ? (AppLocalizations.of(context).l10nAuto_2493d9fc(diffMin))
            : (AppLocalizations.of(context).l10nAuto_95438b77));
    final courseTitle = formatDisplayCourseName(target.localizedName(locale));
    final rawRoom = target.classroom?.trim() ?? '';
    final room = (rawRoom.isEmpty || rawRoom == '00') ? '' : rawRoom;
    final timeStr = '${target.startTime}–${target.endTime}';

    return Material(
      color: isInClass
          ? cs.primaryContainer.withValues(alpha: 0.85)
          : cs.primaryContainer.withValues(alpha: 0.45),
      child: InkWell(
        onTap: () => context.push(RoutePaths.schedule),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: expandHeight ? 88 : 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: expandHeight ? 20 : 16,
                vertical: expandHeight ? 18 : 14,
              ),
              child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isInClass ? cs.primary : cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  isInClass
                      ? Icons.menu_book_rounded
                      : Icons.schedule_rounded,
                  color: isInClass ? cs.onPrimary : cs.onSecondaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isInClass) ...[
                          Container(
                            width: 6.5,
                            height: 6.5,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Expanded(
                          child: Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isInClass
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      courseTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      room.isNotEmpty ? '$timeStr · $room' : timeStr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                    if (isInClass) ...[
                      const SizedBox(height: 6),
                      Builder(
                        builder: (context) {
                          final sMin = _toMinutes(target.startTime) ?? 0;
                          final eMin = _toMinutes(target.endTime) ?? sMin;
                          final now = DateTime.now();
                          final curMin = now.hour * 60 + now.minute;
                          final totalMin = (eMin - sMin).clamp(1, 600);
                          final elapsedMin = (curMin - sMin).clamp(0, totalMin);
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: elapsedMin / totalMin,
                              minHeight: 5,
                              backgroundColor: cs.surface.withValues(alpha: 0.5),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              if (isInClass || diffMin <= 10)
                FilledButton.tonal(
                  onPressed: () => context.push(RoutePaths.irs),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('IRS'),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: cs.onSurfaceVariant,
                  size: 20,
                ),
            ],
          ),
        ),
        ),
        ),
      ),
    );
  }
}

/// 天氣卡片 (使用真實 Open-Meteo API)
class _WeatherCard extends ConsumerWidget {
  const _WeatherCard({this.expandHeight = false});

  final bool expandHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final (isInitialLoading, error, data) = ref.watch(
      weatherProvider.select(
        (s) => (s.isLoading && s.data == null, s.error, s.data),
      ),
    );
    final notifier = ref.read(weatherProvider.notifier);

    return _buildWeatherCard(
      context,
      theme,
      isInitialLoading: isInitialLoading,
      error: error,
      data: data,
      notifier: notifier,
    );
  }

  Widget _buildWeatherCard(
    BuildContext context,
    ThemeData theme, {
    required bool isInitialLoading,
    required String? error,
    required WeatherData? data,
    required WeatherNotifier notifier,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: expandHeight ? MainAxisSize.max : MainAxisSize.min,
          children: [
            // 初次載入中（只顯示這一個圓圈）
            if (isInitialLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: theme.colorScheme.primary),
                ),
              )

            // 錯誤狀態
            else if (error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 48,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        error,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => notifier.fetchWeather(),
                        icon: const Icon(Icons.refresh),
                        label: Text(AppLocalizations.of(context).commonRetry),
                      ),
                    ],
                  ),
                ),
              )

            // 天氣資料
            else if (data != null) ...[
              if (expandHeight)
                Expanded(
                  child: _WeatherContent(
                    data: data,
                    theme: theme,
                    expandHeight: true,
                  ),
                )
              else
                _WeatherContent(data: data, theme: theme),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({
    required this.data,
    required this.theme,
    this.expandHeight = false,
  });

  final WeatherData data;
  final ThemeData theme;
  final bool expandHeight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode.startsWith('en');

    final topRow = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: expandHeight ? 60 : 52,
          height: expandHeight ? 60 : 52,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            data.iconData,
            size: expandHeight ? 34 : 30,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEn ? 'Kaohsiung Weather · Sanmin Dist.' : '高雄天氣・三民區',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.temperatureDisplay,
                style: (expandHeight
                        ? theme.textTheme.displaySmall
                        : theme.textTheme.headlineMedium)
                    ?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.localizedDescription(Localizations.localeOf(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: expandHeight ? MainAxisSize.max : MainAxisSize.min,
      children: [
        topRow,
        if (expandHeight) const Spacer() else const SizedBox(height: 12),
        if (expandHeight)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ExpandedWeatherMetric(
                    icon: Icons.water_drop_outlined,
                    label: l10n.homeWeatherHumidity,
                    value: data.humidityDisplay,
                  ),
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
                Expanded(
                  child: _ExpandedWeatherMetric(
                    icon: Icons.air_outlined,
                    label: l10n.homeWeatherWind,
                    value: data.windSpeedDisplay,
                  ),
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
                Expanded(
                  child: _ExpandedWeatherMetric(
                    icon: Icons.thermostat_outlined,
                    label: l10n.homeWeatherFeelsLike,
                    value: data.apparentTemperatureDisplay,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CompactWeatherMetric(
                  icon: Icons.water_drop_outlined,
                  label: l10n.homeWeatherHumidity,
                  value: data.humidityDisplay,
                ),
                _CompactWeatherMetric(
                  icon: Icons.air_outlined,
                  label: l10n.homeWeatherWind,
                  value: data.windSpeedDisplay,
                ),
                _CompactWeatherMetric(
                  icon: Icons.thermostat_outlined,
                  label: l10n.homeWeatherFeelsLike,
                  value: data.apparentTemperatureDisplay,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ExpandedWeatherMetric extends StatelessWidget {
  const _ExpandedWeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: cs.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _CompactWeatherMetric extends StatelessWidget {
  const _CompactWeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: cs.primary),
        const SizedBox(width: 4),
        Text(
          '$label ',
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurface,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// 快速功能入口
class _QuickActions extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final actions = [
      _QuickActionItem(
        icon: Icons.schedule_outlined,
        label: l10n.scheduleTitle,
        tone: _QuickActionTone.primary,
        route: RoutePaths.schedule,
      ),
      _QuickActionItem(
        icon: Icons.public_rounded,
        label: l10n.homeActionLinks,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.campusLinks,
      ),
      _QuickActionItem(
        icon: Icons.mail_outline_rounded,
        label: l10n.homeActionMail,
        tone: _QuickActionTone.primary,
        route: RoutePaths.mail,
        badgeCount: ref.watch(mailProvider.select((s) => s.inboxUnreadCount)),
      ),
      _QuickActionItem(
        icon: Icons.quiz_outlined,
        label: l10n.navIrs,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.irs,
      ),
      _QuickActionItem(
        icon: Icons.school_outlined,
        label: Localizations.localeOf(context).languageCode.startsWith('en')
            ? 'Grades'
            : '成績查詢',
        tone: _QuickActionTone.primary,
        route: RoutePaths.grades,
      ),
      _QuickActionItem(
        icon: Icons.calendar_today_outlined,
        label: l10n.navCalendar,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.calendar,
      ),
      _QuickActionItem(
        icon: Icons.article_outlined,
        label: l10n.homeActionNews,
        tone: _QuickActionTone.primary,
        route: RoutePaths.news,
      ),
      _QuickActionItem(
        icon: Icons.rate_review_outlined,
        label: l10n.evaluationTitle,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.evaluation,
        badgeLabel: 'New',
      ),
      _QuickActionItem(
        icon: Icons.settings_outlined,
        label: l10n.navSettings,
        tone: _QuickActionTone.primary,
        route: RoutePaths.settings,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeQuickActions,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: context.useSingleRowQuickActions ? 6 : 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: context.useSingleRowQuickActions ? 0.92 : 1.08,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _QuickActionCard(action: action);
          },
        ),
      ],
    );
  }
}

enum _QuickActionTone { primary, secondary, tertiary }

class _QuickActionItem {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.tone,
    required this.route,
    this.badgeCount = 0,
    this.badgeLabel,
  });

  final IconData icon;
  final String label;
  final _QuickActionTone tone;
  final String route;
  final int badgeCount;
  final String? badgeLabel;
}

class _QuickActionCard extends ConsumerWidget {
  const _QuickActionCard({required this.action});

  final _QuickActionItem action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (bgColor, fgColor) = switch (action.tone) {
      _QuickActionTone.primary => (cs.primaryContainer, cs.onPrimaryContainer),
      _QuickActionTone.secondary => (
          cs.secondaryContainer,
          cs.onSecondaryContainer,
        ),
      _QuickActionTone.tertiary => (
          cs.tertiaryContainer,
          cs.onTertiaryContainer,
        ),
    };

    final iconBox = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        action.icon,
        size: 24,
        color: fgColor,
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push(action.route),
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  action.badgeCount > 0
                      ? Badge.count(
                          count: action.badgeCount,
                          maxCount: 999,
                          child: iconBox,
                        )
                      : iconBox,
                  const SizedBox(height: 10),
                  Text(
                    action.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (action.badgeLabel != null)
              Positioned(
                top: 8,
                right: 8,
                child: IgnorePointer(
                  child: Badge(
                    label: Text(action.badgeLabel!),
                    backgroundColor: cs.tertiary,
                    textColor: cs.onTertiary,
                    largeSize: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    textStyle: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


