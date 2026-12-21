// 主畫面
// 顯示使用者名稱、學號、高雄天氣 (預留介面)
//
// 待整合:
// - 真實天氣 API (OpenWeatherMap / CWB / 其他)
// - 使用者個人資料從 AuthController 取得

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../campus_info/pages/qr_scanner_page.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr/qr.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core.dart';
import '../../../core/api/services/wac_gate_qr_service.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../../mail/providers/mail_providers.dart';

DateTime? _homeLastBackPressedAt;

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final userProfile = authState.userProfile;
    final userId = authState.userId ?? '';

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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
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
                            final effectiveId = userId.trim().isNotEmpty
                                ? userId.trim()
                                : (ref.read(authControllerProvider).userId ?? '').trim();
                            if (effectiveId.isEmpty) return;
                            _showPersonalQrDialog(
                              context,
                              userId: effectiveId,
                              password:
                                  ref.read(authControllerProvider).password ?? '',
                              userName: userProfile?.userName ?? '',
                              deptName: userProfile?.deptName ?? '',
                              grade: userProfile?.grade ?? '',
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
                          userName: userProfile?.userName ?? '',
                          userId: userId,
                          expandHeight: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(child: _WeatherCard()),
                    ],
                  ),
                )
              else ...[
                _WelcomeSection(
                  userName: userProfile?.userName ?? l10n.homeGuestUser,
                  userId: userId,
                ),
                const SizedBox(height: 16),
                const _WeatherCard(),
              ],
              const SizedBox(height: 20),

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
        horizontal: expandHeight ? 24 : 20,
        vertical: 20,
      ),
      child: Row(
        children: [
          M3ScallopedAvatar(
            size: expandHeight ? 72 : 56,
            backgroundColor: cs.primaryContainer,
            child: Icon(
              Icons.person_rounded,
              size: expandHeight ? 36 : 28,
              color: cs.onPrimaryContainer,
            ),
          ),
          SizedBox(width: expandHeight ? 20 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: expandHeight
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Text(
                  l10n.homeWelcomeBack(userName),
                  style: (expandHeight
                          ? theme.textTheme.headlineSmall
                          : theme.textTheme.titleLarge)
                      ?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: expandHeight ? 6 : 4),
                Text(
                  l10n.homeStudentId(userId),
                  style: (expandHeight
                          ? theme.textTheme.bodyLarge
                          : theme.textTheme.bodyMedium)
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
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: expandHeight ? 24 : 20,
              vertical: expandHeight ? 16 : 14,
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
    final courseTitle = target.localizedName(locale);
    final rawRoom = target.classroom?.trim() ?? '';
    final room = (rawRoom.isEmpty || rawRoom == '00') ? '' : rawRoom;
    final timeStr = '${target.startTime}–${target.endTime}';

    return Material(
      color: isInClass
          ? cs.primaryContainer.withValues(alpha: 0.85)
          : cs.primaryContainer.withValues(alpha: 0.45),
      child: InkWell(
        onTap: () => context.go(RoutePaths.schedule),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  onPressed: () => context.go(RoutePaths.irs),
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
    );
  }
}

/// 天氣卡片 (使用真實 Open-Meteo API)
class _WeatherCard extends ConsumerWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final weatherState = ref.watch(weatherProvider);
    final notifier = ref.read(weatherProvider.notifier);

    return _buildWeatherCard(context, ref, theme, weatherState, notifier);
  }

  Widget _buildWeatherCard(BuildContext context, WidgetRef ref, ThemeData theme,
      WeatherState weatherState, WeatherNotifier notifier) {
    final isInitialLoading = weatherState.isLoading && weatherState.data == null;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.wb_sunny_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).homeWeatherTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 初次載入中（只顯示這一個圓圈）
            if (isInitialLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: theme.colorScheme.primary),
                ),
              )

            // 錯誤狀態
            else if (weatherState.error != null)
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
                        weatherState.error!,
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
            else if (weatherState.data != null) ...[
              _WeatherContent(data: weatherState.data!, theme: theme),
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
  });

  final WeatherData data;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 上半部：天氣圖示 + 溫度與天氣狀態
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                data.iconData,
                size: 34,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        data.temperatureDisplay,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          data.localizedDescription(Localizations.localeOf(context)),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context).homeWeatherLocation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // 下半部：濕度 / 風速 / 體感三格 M3 資訊條
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: _WeatherMetricTile(
                  icon: Icons.water_drop_outlined,
                  label: AppLocalizations.of(context).homeWeatherHumidity,
                  value: data.humidityDisplay,
                ),
              ),
              Container(
                width: 1,
                height: 32,
                color: colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
              Expanded(
                child: _WeatherMetricTile(
                  icon: Icons.air_outlined,
                  label: AppLocalizations.of(context).homeWeatherWind,
                  value: data.windSpeedDisplay,
                ),
              ),
              Container(
                width: 1,
                height: 32,
                color: colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
              Expanded(
                child: _WeatherMetricTile(
                  icon: Icons.thermostat_outlined,
                  label: AppLocalizations.of(context).homeWeatherFeelsLike,
                  value: data.apparentTemperatureDisplay,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeatherMetricTile extends StatelessWidget {
  const _WeatherMetricTile({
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
    final colorScheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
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
        icon: Icons.calendar_today_outlined,
        label: l10n.navCalendar,
        tone: _QuickActionTone.primary,
        route: RoutePaths.calendar,
      ),
      _QuickActionItem(
        icon: Icons.article_outlined,
        label: l10n.homeActionNews,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.news,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeQuickActions,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: context.useSingleRowQuickActions ? 6 : 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: context.useSingleRowQuickActions ? 0.92 : 1.02,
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
  });

  final IconData icon;
  final String label;
  final _QuickActionTone tone;
  final String route;
  final int badgeCount;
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
        child: Padding(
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
      ),
    );
  }
}

const MethodChannel _screenBrightnessChannel =
    MethodChannel('com.potatossever.ikmuplus/irs_monitor');

Future<void> _showPersonalQrDialog(
  BuildContext context, {
  required String userId,
  required String password,
  required String userName,
  String deptName = '',
  String grade = '',
  required bool isEn,
}) async {
  if (!kIsWeb) {
    try {
      await _screenBrightnessChannel.invokeMethod<void>(
        'setScreenBrightness',
        <String, dynamic>{'brightness': 1.0},
      );
    } catch (_) {}
  }

  try {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => _GateQrDialog(
        userId: userId,
        password: password,
        userName: userName,
        deptName: deptName,
        grade: grade,
        isEn: isEn,
      ),
    );
  } finally {
    if (!kIsWeb) {
      try {
        await _screenBrightnessChannel.invokeMethod<void>(
          'setScreenBrightness',
          <String, dynamic>{'brightness': -1.0},
        );
      } catch (_) {}
    }
  }
}

class _GateQrDialog extends StatefulWidget {
  const _GateQrDialog({
    required this.userId,
    required this.password,
    required this.userName,
    required this.deptName,
    required this.grade,
    required this.isEn,
  });

  final String userId;
  final String password;
  final String userName;
  final String deptName;
  final String grade;
  final bool isEn;

  @override
  State<_GateQrDialog> createState() => _GateQrDialogState();
}

class _GateQrDialogState extends State<_GateQrDialog> with SingleTickerProviderStateMixin {
  GateQrResult? _result;
  String? _error;
  bool _isLoading = true;
  // ignore: unused_field
  int _remainingSec = 0;
  int _totalSec = 30;
  Timer? _countdownTimer;
  late final AnimationController _ringController;
  String _resolvedDeptGrade = '';

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(vsync: this, duration: const Duration(seconds: 30));
    _resolvedDeptGrade = [
      if (widget.deptName.trim().isNotEmpty) widget.deptName.trim(),
      if (widget.grade.trim().isNotEmpty)
        AppLocalizations.of(context).l10nAuto_2590ff82(widget.grade.trim()),
    ].join(' · ');
    unawaited(_loadCachedDeptGrade());
    unawaited(_fetchQr());
  }

  (String, String) _splitDeptGrade(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return ('', '');
    final m = RegExp(
      r'^(.*?)(?:\s*[·•]\s*|\s+)((?:\d+|一|二|三|四|五|六|七)\s*年級|Year\s*\d+)$',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (m != null) {
      return (m.group(1)!.trim(), m.group(2)!.trim());
    }
    return (trimmed, '');
  }

  Future<void> _loadCachedDeptGrade() async {
    if (_resolvedDeptGrade.isNotEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('wac_dept_grade_v2_${widget.userId.trim()}');
      if (mounted && cached != null && cached.trim().isNotEmpty) {
        setState(() => _resolvedDeptGrade = cached.trim());
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _ringController.dispose();
    super.dispose();
  }

  Future<void> _fetchQr() async {
    _countdownTimer?.cancel();
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final res = await WacGateQrService.instance.fetchGateQr(
        userId: widget.userId,
        password: widget.password,
      );
      if (!mounted) return;
      final left = res.remainingSeconds.clamp(1, 120);
      setState(() {
        _result = res;
        _remainingSec = left;
        _totalSec = left > 0 ? left : 30;
        _isLoading = false;
        _error = null;
      });
      _ringController.duration = Duration(seconds: _totalSec);
      _ringController.forward(from: 0.0);
      _startCountdown();

      if (_resolvedDeptGrade.isEmpty) {
        unawaited(
          WacGateQrService.instance
              .fetchStudentDeptGrade(
                userId: widget.userId,
                password: widget.password,
              )
              .then((dept) {
            if (mounted && dept != null && dept.isNotEmpty) {
              setState(() => _resolvedDeptGrade = dept);
            }
          }),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = _result?.remainingSeconds ?? 0;
      if (left <= 0) {
        timer.cancel();
        unawaited(_fetchQr());
      } else {
        setState(() => _remainingSec = left);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEn = widget.isEn;
    final size = MediaQuery.sizeOf(context);
    final isNarrow = size.width < 600;

    final cardWidth = isNarrow
        ? (size.height * 0.72).clamp(430.0, 560.0)
        : 480.0;
    final cardHeight = isNarrow
        ? (size.width - 28).clamp(270.0, 350.0)
        : 296.0;

    final card = Dismissible(
      key: const ValueKey<String>('digital_student_id_dismiss'),
      direction: DismissDirection.vertical,
      onDismissed: (_) => Navigator.of(context).pop(),
      child: _buildStudentIdCard(
        theme,
        cs,
        isEn,
        width: cardWidth,
        height: cardHeight,
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => Navigator.of(context).pop(),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: isNarrow
                ? RotatedBox(quarterTurns: 1, child: card)
                : card,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentIdCard(
    ThemeData theme,
    ColorScheme cs,
    bool isEn, {
    required double width,
    required double height,
  }) {
    final qrBoxSize = (height - 44).clamp(186.0, 224.0);

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primaryContainer,
            cs.surfaceContainerHighest,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左側：大圓框 QR Code + M3E 貝殼花瓣逆時針波浪倒數外框（點擊圖片重新整理）
          GestureDetector(
            onTap: _isLoading ? null : _fetchQr,
            child: SizedBox(
              width: qrBoxSize,
              height: qrBoxSize,
              child: AnimatedBuilder(
                animation: _ringController,
                builder: (context, child) {
                  final smoothProgress = (_isLoading || _error != null)
                      ? 1.0
                      : (1.0 - _ringController.value).clamp(0.0, 1.0);
                  final warningT =
                      ((0.35 - smoothProgress) / 0.25).clamp(0.0, 1.0);
                  final ringColor = _isLoading
                      ? cs.primary
                      : Color.lerp(cs.primary, cs.error, warningT)!;
                  return CustomPaint(
                    painter: _ScallopedCountdownRingPainter(
                      progress: smoothProgress,
                      phase: _ringController.value * 2 * math.pi * 9.0,
                      color: ringColor,
                      trackColor: cs.onSurface.withValues(alpha: 0.14),
                    ),
                    child: child,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : _error != null
                            ? Icon(Icons.refresh_rounded, color: cs.error, size: 36)
                            : SizedBox(
                                width: qrBoxSize * 0.62,
                                height: qrBoxSize * 0.62,
                                child: CustomPaint(
                                  painter: _PersonalQrCodePainter(
                                    data: _result!.qrData,
                                  ),
                                ),
                              ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 22),
          // 右側：高雄醫學大學 -> 姓名 + 年級膠囊 -> 科系 -> 學號 -> 條碼
          Expanded(
            child: () {
              final (dept, grade) = _splitDeptGrade(_resolvedDeptGrade);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(Icons.school_rounded, size: 19, color: cs.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).l10nAuto_89e9ba34,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        widget.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      if (grade.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            grade,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (dept.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      dept,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context).l10nAuto_f70d2f4b(widget.userId),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: CustomPaint(
                    painter: _Code39BarcodePainter(
                      data: widget.userId.trim(),
                    ),
                  ),
                ),
              ],
            );
            }(),
          ),
        ],
      ),
    );
  }
}

class _ScallopedCountdownRingPainter extends CustomPainter {
  _ScallopedCountdownRingPainter({
    required this.progress,
    required this.phase,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final double phase;
  final Color color;
  final Color trackColor;

  Path _buildWavyArcPath(
    Offset center,
    double baseRadius,
    double startAngle,
    double sweepAngle,
    int lobes,
    double amplitude,
  ) {
    final steps = math.max(24, (sweepAngle.abs() * 45).round());
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final frac = i / steps;
      final angle = startAngle + frac * sweepAngle;
      final r = baseRadius + amplitude * math.sin(lobes * angle + phase);
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2 - 5;
    const strokeW = 4.5;
    const lobes = 18;
    final petalFactor = ((0.97 - progress) / 0.04).clamp(0.0, 1.0);
    final amplitude = baseRadius * 0.028 * petalFactor;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    if (progress <= 0.005) {
      canvas.drawPath(
        _buildWavyArcPath(center, baseRadius, -math.pi / 2, 2 * math.pi, lobes, amplitude),
        trackPaint,
      );
      return;
    }

    if (progress >= 0.995) {
      canvas.drawPath(
        _buildWavyArcPath(center, baseRadius, -math.pi / 2, 2 * math.pi, lobes, amplitude),
        activePaint,
      );
      return;
    }

    const gapAngle = 0.10;
    final startAngle = -math.pi / 2 + (1.0 - progress) * 2 * math.pi;
    final sweepAngle = progress * 2 * math.pi;

    // 1. 畫剩餘（已流逝）的灰色波浪軌道
    final inactiveSweep = 2 * math.pi - sweepAngle - gapAngle * 2;
    if (inactiveSweep > 0.05) {
      canvas.drawPath(
        _buildWavyArcPath(
          center,
          baseRadius,
          -math.pi / 2 + gapAngle,
          inactiveSweep,
          lobes,
          amplitude,
        ),
        trackPaint,
      );
    }

    // 2. 畫活躍的彩色波浪弧線
    canvas.drawPath(
      _buildWavyArcPath(center, baseRadius, startAngle, sweepAngle, lobes, amplitude),
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScallopedCountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.color != color;
  }
}

class _Code39BarcodePainter extends CustomPainter {
  _Code39BarcodePainter({required this.data});

  final String data;

  static const Map<String, String> _code39 = {
    '0': 'nnnwwnwnn', '1': 'wnnwnnnnw', '2': 'nnwwnnnnw',
    '3': 'wnwwnnnnn', '4': 'nnnwwnnnw', '5': 'wnnwwnnnn',
    '6': 'nnwwwnnnn', '7': 'nnnwnnwnw', '8': 'wnnwnnwnn',
    '9': 'nnwwnnwnn', 'A': 'wnnnnwnnw', 'B': 'nnwnnwnnw',
    'C': 'wnwnnwnnn', 'D': 'nnnnwwnnw', 'E': 'wnnnwwnnn',
    'F': 'nnwnwwnnn', 'G': 'nnnnnwwnw', 'H': 'wnnnnwwnn',
    'I': 'nnwnnwwnn', 'J': 'nnnnwwwnn', 'K': 'wnnnnnnww',
    'L': 'nnwnnnnww', 'M': 'wnwnnnnwn', 'N': 'nnnnwnnww',
    'O': 'wnnnwnnwn', 'P': 'nnwnwnnwn', 'Q': 'nnnnnnwww',
    'R': 'wnnnnnwwn', 'S': 'nnwnnnwwn', 'T': 'nnnnwnwwn',
    'U': 'wwnnnnnnw', 'V': 'nwwnnnnnw', 'W': 'wwwnnnnnn',
    'X': 'nwnnwnnnw', 'Y': 'wwnnwnnnn', 'Z': 'nwwnwnnnn',
    '-': 'nwnnnnwnw', '.': 'wwnnnnwnn', ' ': 'nwwnnnwnn',
    '*': 'nwnnwnwnn',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final encoded = '*${data.toUpperCase()}*';
    final modules = <int>[];
    for (int c = 0; c < encoded.length; c++) {
      final pattern = _code39[encoded[c]];
      if (pattern == null) continue;
      for (int i = 0; i < 9; i++) {
        final isBar = i.isEven;
        final w = pattern[i] == 'w' ? 3 : 1;
        for (int k = 0; k < w; k++) {
          modules.add(isBar ? 1 : 0);
        }
      }
      modules.add(0);
    }
    if (modules.isEmpty) return;

    final unitW = size.width / modules.length;
    final paint = Paint()..color = Colors.black;
    for (int i = 0; i < modules.length; i++) {
      if (modules[i] == 1) {
        canvas.drawRect(
          Rect.fromLTWH(i * unitW, 0, unitW + 0.15, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Code39BarcodePainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

class _PersonalQrCodePainter extends CustomPainter {
  _PersonalQrCodePainter({required String data})
      : _qrImage = QrImage(
          QrCode(
            payload: QrPayload.fromString(data),
            errorCorrectLevel: QrErrorCorrectLevel.high,
          ),
        );

  final QrImage _qrImage;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final count = _qrImage.moduleCount;
    if (count <= 0) return;

    final moduleSize = size.width / count;
    final darkPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    for (int y = 0; y < count; y++) {
      for (int x = 0; x < count; x++) {
        if (_qrImage.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(
              x * moduleSize,
              y * moduleSize,
              moduleSize + 0.3,
              moduleSize + 0.3,
            ),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PersonalQrCodePainter oldDelegate) => false;
}

