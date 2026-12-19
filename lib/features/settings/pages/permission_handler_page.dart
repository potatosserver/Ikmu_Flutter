// 權限授權引導頁（搬移並改編自 YouBike-Flutter 的 PermissionHandlerPage 設計）
// 支援「通知權限」與「電池優化豁免」兩步驟授權流程，供 IRS 背景自動偵測使用

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/permission_service.dart';
import '../../../routing/route_paths.dart';

/// 權限類型：通知權限 或 電池優化豁免
enum AppPermissionType {
  notification,
  batteryOptimization,
}

class PermissionHandlerPage extends StatefulWidget {
  const PermissionHandlerPage({
    super.key,
    this.initialType = AppPermissionType.notification,
    this.returnToPrevious = false,
  });

  /// 起始權限步驟
  final AppPermissionType initialType;

  /// 完成後是否直接 pop 返回上一頁（否則導向首頁）
  final bool returnToPrevious;

  @override
  State<PermissionHandlerPage> createState() => _PermissionHandlerPageState();
}

class _PermissionHandlerPageState extends State<PermissionHandlerPage>
    with WidgetsBindingObserver {
  final AppPermissionService _perm = AppPermissionService.instance;

  late AppPermissionType _currentType;
  bool _permissionGranted = false;
  bool _permissionSkipped = false;
  bool _checked = false;

  bool get _hasBatteryStep => !kIsWeb && Platform.isAndroid;

  String get _skipKey => _currentType == AppPermissionType.notification
      ? PermissionPrefKeys.skipNotification
      : PermissionPrefKeys.skipBatteryOptimization;

  @override
  void initState() {
    super.initState();
    _currentType = widget.initialType;
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    final granted = await _readGranted();
    final prefs = await SharedPreferences.getInstance();
    final skipped = prefs.getBool(_skipKey) ?? false;
    if (!mounted) return;
    setState(() {
      _permissionGranted = granted;
      _permissionSkipped = !granted && skipped;
      _checked = true;
    });
  }

  Future<bool> _readGranted() async {
    switch (_currentType) {
      case AppPermissionType.notification:
        return _perm.isNotificationGranted();
      case AppPermissionType.batteryOptimization:
        return _perm.isBatteryOptimizationIgnored();
    }
  }

  Future<void> _requestPermission() async {
    final AppPermissionResult result;
    final String permLabel;

    switch (_currentType) {
      case AppPermissionType.notification:
        result = await _perm.requestNotification();
        permLabel = AppLocalizations.of(context).irsBgPermNotif;
        break;
      case AppPermissionType.batteryOptimization:
        result = await _perm.requestIgnoreBatteryOptimization();
        permLabel = AppLocalizations.of(context).irsBgPermBattery;
        break;
    }

    if (!mounted) return;
    switch (result) {
      case AppPermissionResult.granted:
      case AppPermissionResult.unavailable:
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_skipKey, false);
        if (!mounted) return;
        setState(() {
          _permissionGranted = true;
          _permissionSkipped = false;
        });
        return;
      case AppPermissionResult.permanentlyDenied:
        await _perm.showPermanentlyDeniedDialog(
          context,
          permissionName: permLabel,
        );
        return;
      case AppPermissionResult.denied:
        return;
    }
  }

  Future<void> _showSkipWarningDialog() async {
    final l10n = AppLocalizations.of(context);
    final isNotification = _currentType == AppPermissionType.notification;
    final title = isNotification
        ? l10n.permSkipNotifTitle
        : l10n.permSkipBatteryTitle;
    final desc = isNotification
        ? l10n.permSkipNotifDesc
        : l10n.permSkipBatteryDesc;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(desc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.permSkipConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_skipKey, true);
      if (!mounted) return;
      setState(() => _permissionSkipped = true);
    }
  }

  Future<void> _goNext() async {
    // 通知權限完成後，Android 接著進行電池優化豁免步驟
    if (_currentType == AppPermissionType.notification && _hasBatteryStep) {
      setState(() {
        _currentType = AppPermissionType.batteryOptimization;
        _checked = false;
        _permissionGranted = false;
        _permissionSkipped = false;
      });
      await _checkPermission();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PermissionPrefKeys.onboardingCompleted, true);
    if (!mounted) return;

    if (widget.returnToPrevious && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else {
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;
    final canProceed = _permissionGranted || _permissionSkipped;

    if (!_checked) {
      return Scaffold(
        backgroundColor: cs.surface,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final l10n = AppLocalizations.of(context);
    final isNotification = _currentType == AppPermissionType.notification;
    final iconData = isNotification
        ? Icons.notifications_active_rounded
        : Icons.battery_saver_rounded;
    final title = isNotification ? l10n.permNotifTitle : l10n.permBatteryTitle;
    final desc = isNotification ? l10n.permNotifDesc : l10n.permBatteryDesc;

    final isFinalStep = !isNotification || !_hasBatteryStep;
    final stepIndex = isNotification ? 0 : 1;
    final totalSteps = _hasBatteryStep ? 2 : 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness:
            isLight ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: widget.returnToPrevious
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: AppLocalizations.of(context).commonClose,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              )
            : null,
        body: SafeArea(
          child: Column(
            children: [
              // 步驟指示器（對齊簡約 M3 風格）
              if (totalSteps > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(totalSteps, (index) {
                      final active = index == stepIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? cs.primary : cs.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(iconData, size: 52, color: cs.primary),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        desc,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      if (!_permissionGranted && !_permissionSkipped) ...[
                        FilledButton.icon(
                          icon: const Icon(Icons.shield_outlined),
                          label: Text(l10n.permGrantButton),
                          onPressed: _requestPermission,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 14,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: TextButton(
                            onPressed: _showSkipWarningDialog,
                            child: Text(
                              l10n.permSkipButton,
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                          ),
                        ),
                      ],
                      if (_permissionGranted)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: cs.tertiary,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.permGrantedLabel,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: cs.tertiary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_permissionSkipped)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            children: [
                              Text(
                                l10n.permSkippedLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _requestPermission,
                                icon: const Icon(Icons.shield_outlined, size: 18),
                                label: Text(l10n.permGrantNow),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: canProceed ? _goNext : null,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      isFinalStep ? l10n.commonDone : l10n.commonContinue,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
