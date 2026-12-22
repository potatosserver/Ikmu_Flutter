// ignore_for_file: invalid_use_of_protected_member

part of 'irs_list_page.dart';

extension _IrsListQuizUi on _IrsListPageState {
  Widget _buildRealtimeSection(ThemeData theme) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.live_tv,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.irsRealtimeQuiz,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_selectedClassId == null || _selectedTeacherNo == null)
                Text(
                  l10n.irsSelectPrompt,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else if (!_isSubscribed && !_isAutoConnecting && !_isRestoringSession)
                OutlinedButton.icon(
                  onPressed: _autoConnectAndSubscribe,
                  icon: const Icon(Icons.cloud_upload, size: 18),
                  label: Text(l10n.irsManualConnect),
                )
              else if (_isAutoConnecting && !_isRestoringSession)
                Text(
                  l10n.irsConnecting,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                IrsConnectionBadge(
                  isConnected: _isConnected,
                  label: _isSubscribed ? l10n.irsConnected : l10n.irsConnecting,
                  color: _isConnected
                      ? theme.colorScheme.tertiary
                      : theme.colorScheme.secondary,
                ),
            ],
          ),

          // 當前題目顯示區
          if (_isSubscribed || _currentQuestion != null) ...[
            const SizedBox(height: 12),
            if (_currentQuestion != null)
              _buildCurrentQuestionCard(theme)
            else
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.hourglass_empty_rounded,
                        size: 24,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.irsWaitingQuestion,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
      ),
    );
  }

  Widget _buildCurrentQuestionCard(ThemeData theme) {
    final q = _currentQuestion!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  q.content,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_periodCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _periodCount <= 10
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_periodCount}s',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (_periodCount > 0) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _totalPeriod > 0
                  ? (_periodCount / _totalPeriod).clamp(0.0, 1.0)
                  : 0,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: _periodCount <= 10
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
          const SizedBox(height: 12),
          if (q.imagePath != null && q.imagePath!.isNotEmpty) ...[
            GestureDetector(
              onTap: () => unawaited(_showImageDialog(q.imagePath!)),
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant,
                    width: 0.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(Icons.image, size: 32),
                    const SizedBox(height: 4),
                    Text(AppLocalizations.of(context).l10nUi_42b71eab),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (q.type == 1)
            _buildQuickQuizInputs(theme)
          else if (q.type == 99)
            _buildExamPaperInputs(theme, q)
          else
            _buildStandardQuestionInputs(theme, q),
        ],
      ),
    );
  }

  Widget _buildQuickQuizInputs(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List<Widget>.generate(5, (index) {
            final value = '${index + 1}';
            return FilledButton.tonal(
              onPressed:
                  _isSubmitting ? null : () => _submitQuickAnswer(value),
              child: Text(value),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).l10nUi_a2fd3dfe,
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => _textAnswer = v,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _isSubmitting
                  ? null
                  : () => _submitQuickAnswer(_textAnswer),
              child: Text(AppLocalizations.of(context).l10nAuto_8bd8c307),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStandardQuestionInputs(
    ThemeData theme,
    IrsRealtimeQuestion q,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (q.options.isNotEmpty) ...<Widget>[
          Text(
            AppLocalizations.of(context).l10nUi_308e00f0,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (q.type == 3)
            ...q.options.map((option) {
              final isSelected = _selectedOptions[option.key] ?? false;
              return CheckboxListTile(
                value: isSelected,
                onChanged: (_) => _toggleOption(option.key, isSingle: false),
                title: Text(
                  '${option.key}. ${option.value}',
                  style: theme.textTheme.bodySmall,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
              );
            })
          else
            RadioGroup<String>(
              groupValue: _selectedOptions.entries
                  .firstWhere(
                    (e) => e.value,
                    orElse: () => const MapEntry<String, bool>('', false),
                  )
                  .key,
              onChanged: (value) {
                if (value != null) _toggleOption(value, isSingle: true);
              },
              child: Column(
                children: q.options.map((option) {
                  return RadioListTile<String>(
                    value: option.key,
                    title: Text(
                      '${option.key}. ${option.value}',
                      style: theme.textTheme.bodySmall,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (q.type == 4) ...<Widget>[
          TextField(
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).l10nUi_8ebb8847,
              border: OutlineInputBorder(),
              isDense: true,
            ),
            maxLines: 2,
            onChanged: (v) => _textAnswer = v,
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isSubmitting ? null : _submitAnswer,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send, size: 18),
            label: Text(_isSubmitting ? AppLocalizations.of(context).l10nUi_ba34bf4e : AppLocalizations.of(context).l10nUi_53c5b8b0),
          ),
        ),
      ],
    );
  }

  bool _isExamSubQuestionAnswered(IrsRealtimeSubQuestion sub) {
    if (sub.questionType == '2') {
      return (_examSingleAnswers[sub.subQuOrder] ?? '').isNotEmpty;
    }
    if (sub.questionType == '3') {
      return (_examMultiAnswers[sub.subQuOrder] ?? <String>{}).isNotEmpty;
    }
    return (_examTextAnswers[sub.subQuOrder] ?? '').trim().isNotEmpty;
  }

  String _examSubTypeLabel(String type) {
    switch (type) {
      case '2':
        return '單選';
      case '3':
        return '多選';
      case '4':
        return '填空';
      default:
        return AppLocalizations.of(context).l10nUi_6b078ba1;
    }
  }

  Widget _buildExamPaperInputs(ThemeData theme, IrsRealtimeQuestion q) {
    final cs = theme.colorScheme;
    final total = q.subQuestions.length;
    final answeredCount =
        q.subQuestions.where(_isExamSubQuestionAnswered).length;
    final progress = total > 0 ? answeredCount / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // 作答進度列
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '試卷作答進度',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    '已完成 $answeredCount / $total 題',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: answeredCount == total ? cs.tertiary : cs.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: answeredCount == total ? cs.tertiary : cs.primary,
                ),
              ),
            ],
          ),
        ),
        ...q.subQuestions.asMap().entries.map((entry) {
          final index = entry.key;
          final sub = entry.value;
          final isAnswered = _isExamSubQuestionAnswered(sub);
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            color: cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isAnswered
                    ? cs.tertiary.withValues(alpha: 0.55)
                    : cs.outlineVariant,
                width: isAnswered ? 1.2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _examSubTypeLabel(sub.questionType),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isAnswered
                              ? cs.tertiaryContainer
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              isAnswered
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 13,
                              color: isAnswered
                                  ? cs.onTertiaryContainer
                                  : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isAnswered ? '已作答' : '未作答',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isAnswered
                                    ? cs.onTertiaryContainer
                                    : cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${index + 1}. ${sub.description}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  if (sub.imgPath != null && sub.imgPath!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () =>
                          unawaited(_showImageDialog(sub.imgPath!)),
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(AppLocalizations.of(context).l10nUi_d5ff8264),
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (sub.questionType == '2')
                    RadioGroup<String>(
                      groupValue: _examSingleAnswers[sub.subQuOrder] ?? '',
                      onChanged: (val) {
                        if (val != null) {
                          setState(
                            () => _examSingleAnswers[sub.subQuOrder] = val,
                          );
                        }
                      },
                      child: Column(
                        children: sub.options.map((opt) {
                          return RadioListTile<String>(
                            value: opt.key,
                            title: Text('${opt.key}. ${opt.value}'),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          );
                        }).toList(),
                      ),
                    )
                  else if (sub.questionType == '3')
                    Column(
                      children: sub.options.map((opt) {
                        final selected =
                            _examMultiAnswers[sub.subQuOrder] ?? <String>{};
                        return CheckboxListTile(
                          value: selected.contains(opt.key),
                          onChanged: (checked) {
                            setState(() {
                              final set = Set<String>.from(selected);
                              if (checked == true) {
                                set.add(opt.key);
                              } else {
                                set.remove(opt.key);
                              }
                              _examMultiAnswers[sub.subQuOrder] = set;
                            });
                          },
                          title: Text('${opt.key}. ${opt.value}'),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      }).toList(),
                    )
                  else
                    TextField(
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).l10nUi_8ebb8847,
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      maxLines: 2,
                      onChanged: (v) {
                        setState(() {
                          _examTextAnswers[sub.subQuOrder] = v;
                        });
                      },
                    ),
                ],
              ),
            ),
          );
        }),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isSubmitting ? null : _submitAnswer,
            icon: _isSubmitting
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.onPrimary,
                    ),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(
              _isSubmitting
                  ? '送出中...'
                  : '送出試卷（已完成 $answeredCount / $total 題）',
            ),
          ),
        ),
      ],
    );
  }


  Future<void> _showImageDialog(String imagePath) async {
    final imageUrl =
        imagePath.startsWith('http') ? imagePath : '${_IrsListPageState._irsImageBaseUrl}$imagePath';
    try {
      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(response.data ?? <int>[]);

      if (!mounted) return;
      unawaited(
        showDialog<void>(
          context: context,
          useRootNavigator: false,
          builder: (ctx) => Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(height: 16),
                const Text(
                  '圖片題目',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                InteractiveViewer(
                  maxScale: 3.0,
                  child: Image.memory(bytes),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(AppLocalizations.of(context).commonClose),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).l10nUi_45d1d843(e))),
      );
    }
  }

}
