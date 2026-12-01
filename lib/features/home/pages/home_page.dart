// 主畫面
// 顯示使用者名稱、學號、高雄天氣 (預留介面)
//
// 待整合:
// - 真實天氣 API (OpenWeatherMap / CWB / 其他)
// - 使用者個人資料從 AuthController 取得

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final userProfile = authState.userProfile;
    final userId = authState.userId ?? '';

    final isWide = context.isWideAspect;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(weatherProvider.notifier).fetchWeather(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

/// 歡迎區塊
class _WelcomeSection extends StatelessWidget {
  const _WelcomeSection({
    required this.userName,
    required this.userId,
  });

  final String userName;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person_outline,
                    size: 28,
                    color: theme.colorScheme.onPrimaryContainer,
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
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.appSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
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
    final isBackgroundRefreshing =
        weatherState.isLoading && weatherState.data != null;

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
                const Spacer(),
                if (isBackgroundRefreshing)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.primary,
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
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final actions = [
      _QuickActionItem(
        icon: Icons.calendar_today_outlined,
        label: l10n.homeActionCalendar,
        color: const Color(0xFF1A73E8),
        route: RoutePaths.calendar,
      ),
      _QuickActionItem(
        icon: Icons.meeting_room_outlined,
        label: l10n.homeActionClassroom,
        color: const Color(0xFF1E8E3E),
        route: RoutePaths.classroom,
      ),
      _QuickActionItem(
        icon: Icons.schedule_outlined,
        label: l10n.homeActionSchedule,
        color: const Color(0xFFE37400),
        route: RoutePaths.schedule,
      ),
      _QuickActionItem(
        icon: Icons.quiz_outlined,
        label: l10n.homeActionIrs,
        color: const Color(0xFF00897B),
        route: RoutePaths.irs,
      ),
      _QuickActionItem(
        icon: Icons.article_outlined,
        label: l10n.homeActionNews,
        color: const Color(0xFFD93025),
        route: RoutePaths.news,
      ),
      _QuickActionItem(
        icon: Icons.settings_outlined,
        label: l10n.homeActionSettings,
        color: const Color(0xFF5C6BC0),
        route: RoutePaths.settings,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeQuickActions,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: context.useSingleRowQuickActions ? 6 : 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: context.useSingleRowQuickActions ? 0.92 : 1.0,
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

class _QuickActionItem {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String route;
}

class _QuickActionCard extends ConsumerWidget {
  const _QuickActionCard({required this.action});

  final _QuickActionItem action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tonalScheme = ColorScheme.fromSeed(
      seedColor: action.color,
      brightness: theme.brightness,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.go(action.route),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tonalScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  action.icon,
                  size: 24,
                  color: tonalScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                action.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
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