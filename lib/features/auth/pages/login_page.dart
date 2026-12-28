// 登入頁面
// 使用 Material 3 設計、Riverpod 狀態管理、響應式佈局

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core.dart';
import '../../../core/auth/review_demo_account.dart';
import '../../../core/config/app_environment.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/responsive.dart';
import '../../../shared/widgets/kmu_logo.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _userIdController;
  late final TextEditingController _passwordController;
  late bool _rememberMe;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authControllerProvider);
    final isWebSim = AppEnvironment.isWebSimulator;
    _userIdController = TextEditingController(
      text: isWebSim ? ReviewDemoAccount.userId : (authState.userId ?? ''),
    );
    _passwordController = TextEditingController(
      text: isWebSim ? ReviewDemoAccount.password : (authState.password ?? ''),
    );
    _rememberMe = isWebSim || authState.rememberMe;
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      await ref.read(authControllerProvider.notifier).login(
            userId: _userIdController.text.trim(),
            password: _passwordController.text,
            rememberMe: _rememberMe,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return ResponsiveLayout(
      child: Scaffold(
        body: SafeAreaAdapter(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(ResponsiveSpacing.responsive(context, mobile: 24, tablet: 32, desktop: 48)),
                  child: ResponsiveContainer(
                    mobileMaxWidth: double.infinity,
                    tabletMaxWidth: 440,
                    desktopMaxWidth: 440,
                    child: Card(
                      elevation: context.responsive.isMobile ? 0 : 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(ResponsiveRadius.responsive(context, mobile: 16, desktop: 20)),
                      ),
                      child: Padding(
                        padding: const ResponsiveValue<EdgeInsetsGeometry>(
                          mobile: EdgeInsets.all(24),
                          tablet: EdgeInsets.all(32),
                          desktop: EdgeInsets.all(40),
                        ).resolve(context),
                        child: KeyedSubtree(
                          key: ValueKey(Localizations.localeOf(context).languageCode),
                          child: Form(
                            key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Logo - 高醫校徽向量圖
                              Center(
                                child: KmuLogo(
                                  size: const ResponsiveValue<double>(
                                    mobile: 112,
                                    tablet: 128,
                                    desktop: 140,
                                  ).resolve(context),
                                ),
                              ),
                              SizedBox(height: ResponsiveSpacing.responsive(context, mobile: 18, desktop: 24)),

                              Text(
                                'Ikmu Plus',
                                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: ResponsiveSpacing.responsive(context, mobile: 6, desktop: 10)),
                              Text(
                                AppLocalizations.of(context).appSubtitle,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                          SizedBox(height: ResponsiveSpacing.responsive(context, mobile: 28, desktop: 36)),

                          // 錯誤訊息
                          if (authState.error != null)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(ResponsiveSpacing.responsive(context, mobile: 12, desktop: 16)),
                              margin: EdgeInsets.only(bottom: ResponsiveSpacing.responsive(context, mobile: 16, desktop: 20)),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(ResponsiveRadius.responsive(context, mobile: 8, desktop: 10)),
                              ),
                              child: Text(
                                _localizeAuthError(
                                  authState.error!,
                                  Localizations.localeOf(context).languageCode == 'en',
                                ),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onErrorContainer,
                                  fontSize: const ResponsiveValue<double>(
                                    mobile: 14,
                                    tablet: 15,
                                    desktop: 16,
                                  ).resolve(context),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                          // 帳號輸入
                          TextFormField(
                            controller: _userIdController,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context).loginAccountLabel,
                              prefixIcon: const Icon(Icons.person_outline),
                              contentPadding: const ResponsiveValue<EdgeInsetsGeometry>(
                                mobile: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                desktop: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              ).resolve(context),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context).loginAccountRequired;
                              }
                              return null;
                            },
                            textInputAction: TextInputAction.next,
                            enabled: !authState.isLoading,
                            style: TextStyle(
                              fontSize: const ResponsiveValue<double>(
                                mobile: 16,
                                tablet: 17,
                                desktop: 18,
                              ).resolve(context),
                            ),
                          ),
                          SizedBox(height: ResponsiveSpacing.responsive(context, mobile: 14, desktop: 18)),

                          // 密碼輸入
                          TextFormField(
                            controller: _passwordController,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context).loginPasswordLabel,
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                              contentPadding: const ResponsiveValue<EdgeInsetsGeometry>(
                                mobile: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                desktop: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              ).resolve(context),
                            ),
                            obscureText: _obscurePassword,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context).loginPasswordRequired;
                              }
                              return null;
                            },
                            textInputAction: TextInputAction.done,
                            enabled: !authState.isLoading,
                            onFieldSubmitted: (_) => _handleLogin(),
                            style: TextStyle(
                              fontSize: const ResponsiveValue<double>(
                                mobile: 16,
                                tablet: 17,
                                desktop: 18,
                              ).resolve(context),
                            ),
                          ),
                          SizedBox(height: ResponsiveSpacing.responsive(context, mobile: 14, desktop: 18)),

                          // 記住我 + 忘記密碼（避免英文模式文字擠壓換行）
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: authState.isLoading
                                    ? null
                                    : () => setState(() => _rememberMe = !_rememberMe),
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6, top: 4, bottom: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: authState.isLoading
                                            ? null
                                            : (value) => setState(
                                                () => _rememberMe = value ?? false,
                                              ),
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        AppLocalizations.of(context).loginRememberMe,
                                        softWrap: false,
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: authState.isLoading
                                    ? null
                                    : () => _showForgotPasswordDialog(
                                          context,
                                          ref,
                                          initialEsno: _userIdController.text.trim(),
                                        ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  AppLocalizations.of(context).loginForgotPassword,
                                  softWrap: false,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: ResponsiveSpacing.responsive(context, mobile: 20, desktop: 28)),

                          // 登入按鈕
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: authState.isLoading ? null : _handleLogin,
                              child: authState.isLoading
                                  ? SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation(
                                          Theme.of(context).colorScheme.onPrimary,
                                        ),
                                      ),
                                    )
                                  : Text(AppLocalizations.of(context).loginSignIn),
                            ),
                          ),
                          if (authState.canEnterOffline) ...[
                            const SizedBox(height: 12),
                            if (authState.isLoading) ...[
                              Text(
                                AppLocalizations.of(context).loginSlowOfflineHint,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                            ],
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: () => ref
                                    .read(authControllerProvider.notifier)
                                    .enterOfflineBypass(),
                                icon: const Icon(Icons.cloud_off_rounded, size: 18),
                                label: Text(
                                  AppLocalizations.of(context).l10nAuto_0e657c74,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  ),
                ),
              ),
            ),
              ),
              // 右上角語言切換按鈕
              Positioned(
                top: 12,
                right: 16,
                child: _LoginLanguageButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _localizeAuthError(String raw, bool isEn) {
  if (!isEn) return raw;
  if (raw.contains('連線逾時') || raw.contains('TimeoutException')) {
    return 'School server timed out. The university system may be under maintenance or temporarily down.';
  }
  if (raw.contains('無法連線至學校伺服器') || raw.contains('無法連線到伺服器')) {
    return 'Cannot connect to the school server. The university system may be temporarily down or under maintenance.';
  }
  if (raw.contains('帳號或密碼錯誤')) {
    return 'Incorrect ID or password.';
  }
  if (raw.contains('權限不足')) {
    return 'Access denied.';
  }
  if (raw.contains('請求過於頻繁')) {
    return 'Too many requests. Please try again later.';
  }
  if (raw.contains('學校伺服器暫時異常') || raw.contains('伺服器錯誤')) {
    return 'School server error. Please try again later.';
  }
  return raw;
}

/// 登入畫面右上角語言切換按鈕 (M3 PopupMenuButton)
class _LoginLanguageButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentCode = locale?.languageCode ?? Localizations.localeOf(context).languageCode;
    final label = currentCode == 'en' ? 'EN' : '中文';

    return PopupMenuButton<String>(
      tooltip: l10n.settingsLanguage,
      onSelected: (value) {
        final notifier = ref.read(localeProvider.notifier);
        if (value == 'system') {
          notifier.setLanguageCode(null);
        } else {
          notifier.setLanguageCode(value);
        }
      },
      itemBuilder: (context) => [
        CheckedPopupMenuItem<String>(
          value: 'system',
          checked: locale == null,
          child: Text(l10n.settingsLanguageSystem),
        ),
        CheckedPopupMenuItem<String>(
          value: 'zh',
          checked: locale?.languageCode == 'zh',
          child: Text(l10n.settingsLanguageZh),
        ),
        CheckedPopupMenuItem<String>(
          value: 'en',
          checked: locale?.languageCode == 'en',
          child: Text(l10n.settingsLanguageEn),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Material 3 密碼重設對話框 (對接 https://my.kmu.edu.tw/index.php act=resetPwRequest)
Future<void> _showForgotPasswordDialog(
  BuildContext context,
  WidgetRef ref, {
  String initialEsno = '',
}) async {
  final formKey = GlobalKey<FormState>();
  final esnoController = TextEditingController(text: initialEsno);
  var isSubmitting = false;
  var isSubmitted = false;
  String? errorText;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final theme = Theme.of(ctx);
        final colorScheme = theme.colorScheme;

        return AlertDialog(
          title: Text(AppLocalizations.of(context).l10nAuto_87050f4d),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: isSubmitted
                  ? Container(
                      key: const ValueKey('reset_success'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.mark_email_read_outlined,
                            size: 40,
                            color: colorScheme.onTertiaryContainer,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppLocalizations.of(context).resetPwSentHeadline,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onTertiaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppLocalizations.of(context).l10nAuto_4083c833,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onTertiaryContainer,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : Form(
                      key: formKey,
                      child: Column(
                        key: const ValueKey('reset_form'),
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            AppLocalizations.of(context).l10nAuto_a4bcabd3,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (errorText != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                errorText!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: esnoController,
                            enabled: !isSubmitting,
                            autofocus: initialEsno.isEmpty,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context).l10nAuto_26d1d318,
                              prefixIcon: const Icon(Icons.badge_outlined),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? (AppLocalizations.of(context).l10nAuto_746bd0e9)
                                : null,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          actions: isSubmitted
              ? [
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(AppLocalizations.of(context).commonDone),
                  ),
                ]
              : [
                  TextButton(
                    onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                    child: Text(AppLocalizations.of(context).commonCancel),
                  ),
                  FilledButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            setDialogState(() {
                              isSubmitting = true;
                              errorText = null;
                            });
                            final res = await ref
                                .read(endpointsProvider)
                                .auth
                                .requestPasswordReset(esno: esnoController.text);
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              isSubmitting = false;
                              if (res.success) {
                                isSubmitted = true;
                              } else {
                                errorText = res.message;
                              }
                            });
                          },
                    child: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(AppLocalizations.of(context).l10nAuto_8bd8c307),
                  ),
                ],
        );
      },
    ),
  );

  esnoController.dispose();
}
