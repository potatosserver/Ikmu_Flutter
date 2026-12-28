// 高醫信箱帳號與 IMAP / SMTP 伺服器設定表單

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_environment.dart';
import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';
import '../providers/mail_providers.dart';

class MailSettingsSheet extends ConsumerStatefulWidget {
  const MailSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const MailSettingsSheet(),
    );
  }

  @override
  ConsumerState<MailSettingsSheet> createState() => _MailSettingsSheetState();
}

class _MailSettingsSheetState extends ConsumerState<MailSettingsSheet> {
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _imapHostCtrl;
  late final TextEditingController _imapPortCtrl;
  late final TextEditingController _smtpHostCtrl;
  late final TextEditingController _smtpPortCtrl;

  bool _obscurePassword = true;
  bool _showAdvanced = false;
  bool _isTesting = false;
  bool _isSaving = false;
  String? _testMessage;
  bool _testSuccess = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(mailProvider).config;
    _emailCtrl = TextEditingController(text: current?.email ?? '');
    _passwordCtrl = TextEditingController(text: current?.password ?? '');
    _imapHostCtrl = TextEditingController(
      text: current?.imapHost ?? MailAccountConfig.defaultImapHost,
    );
    _imapPortCtrl = TextEditingController(
      text: (current?.imapPort ?? MailAccountConfig.defaultImapPort).toString(),
    );
    _smtpHostCtrl = TextEditingController(
      text: current?.smtpHost ?? MailAccountConfig.defaultSmtpHost,
    );
    _smtpPortCtrl = TextEditingController(
      text: (current?.smtpPort ?? MailAccountConfig.defaultSmtpPort).toString(),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _imapHostCtrl.dispose();
    _imapPortCtrl.dispose();
    _smtpHostCtrl.dispose();
    _smtpPortCtrl.dispose();
    super.dispose();
  }

  MailAccountConfig _buildConfig() {
    final existing = ref.read(mailProvider).config;
    return MailAccountConfig(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      displayName: existing?.displayName ?? '',
      imapHost: _imapHostCtrl.text.trim().isNotEmpty
          ? _imapHostCtrl.text.trim()
          : MailAccountConfig.defaultImapHost,
      imapPort: int.tryParse(_imapPortCtrl.text.trim()) ??
          MailAccountConfig.defaultImapPort,
      smtpHost: _smtpHostCtrl.text.trim().isNotEmpty
          ? _smtpHostCtrl.text.trim()
          : MailAccountConfig.defaultSmtpHost,
      smtpPort: int.tryParse(_smtpPortCtrl.text.trim()) ??
          MailAccountConfig.defaultSmtpPort,
      isCustom: true,
    );
  }

  Future<void> _testConnection() async {
    final l10n = AppLocalizations.of(context);
    final config = _buildConfig();
    if (!config.isValid) {
      setState(() {
        _testSuccess = false;
        _testMessage = l10n.mailSettingsIncomplete;
      });
      return;
    }

    if (ref.read(mailProvider).isDemoMode || AppEnvironment.isWebSimulator) {
      setState(() {
        _testSuccess = true;
        _testMessage = l10n.mailTestSuccess;
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _testMessage = null;
    });

    try {
      await ref.read(kmuMailServiceProvider).testConnection(config);
      if (!mounted) return;
      setState(() {
        _testSuccess = true;
        _testMessage = l10n.mailTestSuccess;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testSuccess = false;
        _testMessage = '${l10n.mailTestFailed}: $e';
      });
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _save() async {
    final config = _buildConfig();
    if (!config.isValid) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(mailProvider.notifier).saveCustomConfig(config);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _resetDefault() async {
    setState(() => _isSaving = true);
    try {
      await ref.read(mailProvider.notifier).resetConfigToDefault();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.mark_email_read_outlined, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.mailSettingsTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: _isSaving ? null : _resetDefault,
                child: Text(l10n.mailResetDefault),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.mailSettingsHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.mailAddressLabel,
              hintText: 'u112345678@kmu.edu.tw',
              prefixIcon: const Icon(Icons.alternate_email_rounded),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: l10n.loginPasswordLabel,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _showAdvanced = !_showAdvanced),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.dns_outlined,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.mailServerAdvanced,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    _showAdvanced
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_showAdvanced) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _imapHostCtrl,
                    decoration: const InputDecoration(
                      labelText: 'IMAP Server',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _imapPortCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _smtpHostCtrl,
                    decoration: const InputDecoration(
                      labelText: 'SMTP Server',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _smtpPortCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_testMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _testSuccess
                    ? cs.tertiaryContainer
                    : cs.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    _testSuccess
                        ? Icons.check_circle_outline_rounded
                        : Icons.error_outline_rounded,
                    size: 18,
                    color: _testSuccess
                        ? cs.onTertiaryContainer
                        : cs.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _testMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _testSuccess
                            ? cs.onTertiaryContainer
                            : cs.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (_isTesting || _isSaving) ? null : _testConnection,
                  icon: _isTesting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_tethering_rounded, size: 18),
                  label: Text(l10n.mailTestConnection),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: (_isTesting || _isSaving) ? null : _save,
                  child: _isSaving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cs.onPrimary,
                          ),
                        )
                      : Text(l10n.mailSaveAndConnect),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
