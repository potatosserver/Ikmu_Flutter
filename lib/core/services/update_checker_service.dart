// 應用程式版本檢查與更新服務（參考 YouBike-Flutter 實作）
// - Google Play 發行版（UPDATE_CHANNEL=google_play）：使用 Android Play Core In-App Update API
// - GitHub 發行版（UPDATE_CHANNEL=github，預設）：檢查 GitHub Releases 最新版本

import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_environment.dart';
import '../utils/logger.dart';

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.isLatest,
    required this.currentVersion,
    required this.latestVersion,
    this.releaseNotesUrl,
    this.githubRelease,
    this.playUpdateInfo,
    this.errorMessage,
  });

  final bool isLatest;
  final String currentVersion;
  final String latestVersion;
  final String? releaseNotesUrl;
  final GithubReleaseInfo? githubRelease;
  final AppUpdateInfo? playUpdateInfo;
  final String? errorMessage;

  bool get hasError => errorMessage != null;
  bool get hasGooglePlayUpdate => playUpdateInfo != null;
}

class GithubReleaseInfo {
  const GithubReleaseInfo({
    required this.tagName,
    required this.htmlUrl,
    required this.body,
    required this.assets,
  });

  factory GithubReleaseInfo.fromJson(Map<String, dynamic> json) {
    return GithubReleaseInfo(
      tagName: json['tag_name'] as String? ?? '',
      htmlUrl: json['html_url'] as String? ?? '',
      body: json['body'] as String? ?? '',
      assets: json['assets'] as List<dynamic>? ?? const <dynamic>[],
    );
  }

  final String tagName;
  final String htmlUrl;
  final String body;
  final List<dynamic> assets;
}

class UpdateCheckerService {
  static const String _githubLatestReleaseUrl =
      'https://api.github.com/repos/potatosserver/Ikmu_Flutter/releases/latest';
  static const String androidPackageName = 'com.potatossever.ikmuplus';

  /// 啟動自動檢查只執行一次的旗標
  static bool _hasRunStartupCheck = false;

  static bool get hasRunStartupCheck => _hasRunStartupCheck;
  static void markStartupCheckDone() => _hasRunStartupCheck = true;

  @visibleForTesting
  static void resetStartupCheckForTesting() => _hasRunStartupCheck = false;

  Future<UpdateCheckResult> checkForUpdate({
    required String currentVersion,
  }) async {
    try {
      if (kIsWeb || AppEnvironment.isWeb || AppEnvironment.isTest) {
        return UpdateCheckResult(
          isLatest: true,
          currentVersion: currentVersion,
          latestVersion: currentVersion,
        );
      }

      if (AppEnvironment.isGooglePlay) {
        final playUpdateInfo = await checkForGooglePlayUpdate();
        return UpdateCheckResult(
          isLatest: playUpdateInfo == null,
          currentVersion: currentVersion,
          latestVersion: currentVersion,
          playUpdateInfo: playUpdateInfo,
        );
      }

      return await _checkGithubLatest(currentVersion);
    } catch (error) {
      return UpdateCheckResult(
        isLatest: true,
        currentVersion: currentVersion,
        latestVersion: currentVersion,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// 檢查 Google Play In-App Update（僅 Android 有效）
  Future<AppUpdateInfo?> checkForGooglePlayUpdate() async {
    if (kIsWeb || AppEnvironment.isWeb || !Platform.isAndroid) {
      return null;
    }

    try {
      final updateInfo = await InAppUpdate.checkForUpdate();
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        return updateInfo;
      }
      return null;
    } catch (error) {
      throw Exception('Google Play update check failed: $error');
    }
  }

  /// 啟動 Google Play 原生更新流程（優先 Immediate，若不允許則改走 Flexible）
  Future<void> startGooglePlayUpdate(AppUpdateInfo updateInfo) async {
    if (updateInfo.updateAvailability != UpdateAvailability.updateAvailable) {
      return;
    }
    if (updateInfo.immediateUpdateAllowed) {
      await InAppUpdate.performImmediateUpdate();
    } else if (updateInfo.flexibleUpdateAllowed) {
      final result = await InAppUpdate.startFlexibleUpdate();
      if (result == AppUpdateResult.success) {
        await InAppUpdate.completeFlexibleUpdate();
      }
    }
  }

  /// 開啟 Google Play 商店頁面
  Future<void> openGooglePlayStore() async {
    final webUri = Uri.parse(
      'https://play.google.com/store/apps/details?id=$androidPackageName',
    );
    if (kIsWeb || AppEnvironment.isWeb) {
      await launchUrl(webUri, mode: LaunchMode.platformDefault);
      return;
    }

    final marketUri = Uri.parse('market://details?id=$androidPackageName');
    try {
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    await launchUrl(webUri, mode: LaunchMode.externalApplication);
  }

  /// 取得 GitHub Releases 最新版本資訊
  Future<GithubReleaseInfo?> getLatestGithubRelease() async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: const <String, String>{
            'Accept': 'application/vnd.github+json',
          },
        ),
      );
      final response = await dio.get<Map<String, dynamic>>(
        _githubLatestReleaseUrl,
      );
      if (response.statusCode != 200 || response.data == null) {
        return null;
      }
      return GithubReleaseInfo.fromJson(response.data!);
    } catch (e) {
      logger.w('[UpdateChecker] 取得 GitHub Release 失敗', error: e);
      return null;
    }
  }

  Future<UpdateCheckResult> _checkGithubLatest(String currentVersion) async {
    final latestRelease = await getLatestGithubRelease();
    if (latestRelease == null) {
      return UpdateCheckResult(
        isLatest: true,
        currentVersion: currentVersion,
        latestVersion: currentVersion,
      );
    }

    final latestVersion = _normalizeVersion(latestRelease.tagName);
    final isLatest = !_isVersionNewer(currentVersion, latestVersion);

    return UpdateCheckResult(
      isLatest: isLatest,
      currentVersion: currentVersion,
      latestVersion: latestVersion,
      releaseNotesUrl: latestRelease.htmlUrl,
      githubRelease: latestRelease,
    );
  }

  String _normalizeVersion(String rawVersion) {
    return rawVersion.trim().replaceFirst(RegExp(r'^[vV]+'), '');
  }

  bool _isVersionNewer(String current, String latest) {
    final currentSegments = _versionSegments(current);
    final latestSegments = _versionSegments(latest);
    for (var i = 0;
        i < currentSegments.length || i < latestSegments.length;
        i++) {
      final currentValue = i < currentSegments.length ? currentSegments[i] : 0;
      final latestValue = i < latestSegments.length ? latestSegments[i] : 0;
      if (latestValue > currentValue) return true;
      if (latestValue < currentValue) return false;
    }
    return false;
  }

  List<int> _versionSegments(String version) {
    return version
        .split(RegExp(r'[\.-]'))
        .map((segment) =>
            int.tryParse(segment.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }
}
