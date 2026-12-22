// ignore_for_file: invalid_use_of_protected_member

part of 'irs_list_page.dart';

extension _IrsListExtrasUi on _IrsListPageState {
  Widget _buildPaperFillSection(ThemeData theme) {
    final l10n = AppLocalizations.of(context);
    final cs = theme.colorScheme;
    final canSubmit =
        (_canSubmitPaperFill || _ctPeriodCount > 0) && !_isSubmitting;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                _isMultiQuestionExpanded = !_isMultiQuestionExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_note_rounded, color: cs.primary, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.irsPaperFillTitle(_paperFillControllers.length),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_ctPeriodCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _ctPeriodCount <= 30
                            ? cs.errorContainer
                            : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: _ctPeriodCount <= 30
                                ? cs.onErrorContainer
                                : cs.onPrimaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatCountdown(_ctPeriodCount),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: _ctPeriodCount <= 30
                                  ? cs.onErrorContainer
                                  : cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    _isMultiQuestionExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_isMultiQuestionExpanded) ...<Widget>[
            const SizedBox(height: 12),
          ...List<Widget>.generate(_paperFillControllers.length, (index) {
            final isLast = index == _paperFillControllers.length - 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _paperFillControllers[index],
                      textInputAction:
                          isLast ? TextInputAction.done : TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: l10n.irsPaperFillInputHint(index + 1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          // 對齊官方 IRSActivity.java btn41 / btn42：可動態增減題數
          Row(
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _addPaperFillField,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.irsPaperFillAddQuestion),
              ),
              const SizedBox(width: 8),
              if (_paperFillControllers.length > 1)
                TextButton.icon(
                  onPressed: _isSubmitting ? null : _removePaperFillField,
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  label: Text(l10n.irsPaperFillRemoveQuestion),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: canSubmit ? _submitPaperFillData : null,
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
                    ? l10n.irsAskSending
                    : (_ctPeriodCount > 0
                        ? l10n.irsPaperFillSubmitAuto
                        : l10n.irsPaperFillSubmit),
              ),
            ),
          ),
          ],
        ],
      ),
      ),
    );
  }

  Widget _buildAskTeacherSection(ThemeData theme) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppLocalizations.of(context).irsAskTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _askController,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).irsAskHint,
              border: const OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Checkbox(
                value: _isAnonymousAsk,
                onChanged: (v) =>
                    setState(() => _isAnonymousAsk = v ?? false),
              ),
              Text(
                AppLocalizations.of(context).irsAskAnonymous,
                style: theme.textTheme.bodyMedium,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed:
                    _isSendingAsk ? null : _sendStudentAsk,
                icon: _isSendingAsk
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.question_answer),
                label: Text(
                  _isSendingAsk
                      ? AppLocalizations.of(context).irsAskSending
                      : AppLocalizations.of(context).irsAskSend,
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  String _formatTimeRange(String start, String end) {
    try {
      final startDate = DateTime.parse(start);
      final endDate = DateTime.parse(end);
      return '${startDate.month}/${startDate.day} ${startDate.hour}:${startDate.minute.toString().padLeft(2, '0')} - ${endDate.hour}:${endDate.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '$start - $end';
    }
  }
}
