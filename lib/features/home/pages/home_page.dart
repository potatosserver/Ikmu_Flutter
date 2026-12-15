// 主畫面
// 顯示使用者名稱、學號、高雄天氣 (預留介面)
//
// 待整合:
// - 真實天氣 API (OpenWeatherMap / CWB / 其他)
// - 使用者個人資料從 AuthController 取得

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr/qr.dart';

import '../../../core.dart';
import '../../../core/api/services/wac_gate_qr_service.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';
import '../../../shared/widgets/m3_expressive.dart';
import '../../courses/pages/my_schedule_page.dart';
import '../../mail/providers/mail_providers.dart';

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

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(weatherProvider.notifier).fetchWeather(),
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
                      tooltip: isEn ? 'Scan Attendance QR Code' : '掃描點名 QR Code',
                      onPressed: () => context.push(RoutePaths.qrScanner),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: isEn ? 'Personal QR Code' : '個人 QR Code',
                      child: GestureDetector(
                        onTap: userId.trim().isEmpty
                            ? null
                            : () => _showPersonalQrDialog(
                                  context,
                                  userId: userId.trim(),
                                  password: ref.read(authControllerProvider).password ?? '',
                                  userName: userProfile?.userName ?? '測試用戶',
                                  isEn: isEn,
                                ),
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
                          userName: userProfile?.userName ?? '測試用戶',
                          userId: userId,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(child: _WeatherCard()),
                    ],
                  ),
                )
              else ...[
                _WelcomeSection(
                  userName: userProfile?.userName ?? '測試用戶',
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
    );
  }
}

/// 歡迎區塊（整合今日「上課中／下一堂課」即時狀態）
class _WelcomeSection extends ConsumerWidget {
  const _WelcomeSection({
    required this.userName,
    required this.userId,
  });

  final String userName;
  final String userId;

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
    final courses = ref.watch(scheduleProvider).courses;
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

    return M3SegmentedContainer(
      outerRadius: 24,
      innerRadius: 6,
      spacing: 3,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              M3ScallopedAvatar(
                size: 56,
                backgroundColor: cs.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: 28,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeWelcomeBack(userName),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.homeStudentId(userId),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
        ? (isEn ? 'In Class · $diffMin min left' : '上課中 · 剩餘 $diffMin 分鐘')
        : (diffMin <= 90
            ? (isEn ? 'Next Class · in $diffMin min' : '下一堂課 · $diffMin 分鐘後')
            : (isEn ? 'Next Class Today' : '今日下一堂課'));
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
                  ],
                ),
              ),
              if (isInClass)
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
                        label: const Text('重試'),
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
        icon: Icons.calendar_today_outlined,
        label: l10n.homeActionCalendar,
        tone: _QuickActionTone.primary,
        route: RoutePaths.calendar,
      ),
      _QuickActionItem(
        icon: Icons.public_rounded,
        label: l10n.homeActionLinks,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.campusLinks,
      ),
      _QuickActionItem(
        icon: Icons.schedule_outlined,
        label: l10n.homeActionSchedule,
        tone: _QuickActionTone.primary,
        route: RoutePaths.schedule,
      ),
      _QuickActionItem(
        icon: Icons.quiz_outlined,
        label: l10n.homeActionIrs,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.irs,
      ),
      _QuickActionItem(
        icon: Icons.article_outlined,
        label: l10n.homeActionNews,
        tone: _QuickActionTone.primary,
        route: RoutePaths.news,
      ),
      _QuickActionItem(
        icon: Icons.mail_outline_rounded,
        label: l10n.homeActionMail,
        tone: _QuickActionTone.tertiary,
        route: RoutePaths.mail,
        badgeCount: ref.watch(mailProvider).inboxUnreadCount,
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
        onTap: () => context.go(action.route),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              action.badgeCount > 0
                  ? Badge.count(
                      count: action.badgeCount,
                      maxCount: 99,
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
        isEn: isEn,
      ),
    );
  } finally {
    if (!kIsWeb) {
      try {
        await _screenBrightnessChannel.invokeMethod<void>(
          'resetScreenBrightness',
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
    required this.isEn,
  });

  final String userId;
  final String password;
  final String userName;
  final bool isEn;

  @override
  State<_GateQrDialog> createState() => _GateQrDialogState();
}

class _GateQrDialogState extends State<_GateQrDialog> {
  GateQrResult? _result;
  String? _error;
  bool _isLoading = true;
  int _remainingSec = 0;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_fetchQr());
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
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
        _isLoading = false;
        _error = null;
      });
      _startCountdown();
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

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2_rounded, color: cs.primary),
          const SizedBox(width: 8),
          Text(isEn ? 'Gate Access QR' : '門禁 QR 碼'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: SizedBox(
              width: 220,
              height: 220,
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: cs.primary),
                          const SizedBox(height: 12),
                          Text(
                            isEn ? 'Issuing dynamic QR...' : '正在取得動態門禁碼...',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline,
                                  color: cs.error, size: 36),
                              const SizedBox(height: 8),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.error,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.tonal(
                                onPressed: _fetchQr,
                                child: Text(isEn ? 'Retry' : '重試'),
                              ),
                            ],
                          ),
                        )
                      : CustomPaint(
                          painter: _PersonalQrCodePainter(
                            data: _result!.qrData,
                          ),
                        ),
            ),
          ),
          const SizedBox(height: 14),
          if (!_isLoading && _error == null)
            Text(
              isEn
                  ? 'Auto-refreshes in ${_remainingSec}s'
                  : '動態驗證碼有效倒數：$_remainingSec 秒',
              style: theme.textTheme.titleMedium?.copyWith(
                color: _remainingSec <= 5 ? cs.error : cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: cs.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.userName.isNotEmpty
                  ? '${widget.userName} · ${widget.userId}'
                  : widget.userId,
              style: theme.textTheme.labelLarge?.copyWith(
                color: cs.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isEn
                ? 'Screen brightness maximized for scanning'
                : '已自動將螢幕調至最亮以利感應',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton.icon(
          onPressed: _isLoading ? null : _fetchQr,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(isEn ? 'Refresh' : '立即更新'),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isEn ? 'Close' : '關閉'),
        ),
      ],
    );
  }
}

class _PersonalQrCodePainter extends CustomPainter {
  _PersonalQrCodePainter({required String data})
      : _qrImage = QrImage(
          QrCode.fromData(
            data: data,
            errorCorrectLevel: QrErrorCorrectLevel.H,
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
