// ignore_for_file: invalid_use_of_protected_member

part of 'irs_list_page.dart';

extension _IrsListSelectorUi on _IrsListPageState {
  Widget _buildNonClassTimeCard(ThemeData theme) {
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final detail = l10n.irsNotClassTimeSubtitle;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_busy_rounded,
                size: 32,
                color: cs.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.irsNotClassTimeTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: _isAutoConnecting ? null : _autoConnectAndSubscribe,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.irsRecheck),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassTeacherSelector(ThemeData theme) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final currentClass =
        _classes.where((c) => c.id == _selectedClassId).firstOrNull;
    final currentTeacher = _teachers
        .where((t) => t.teacherNo == _selectedTeacherNo)
        .firstOrNull;

    if (_isConnected && _isSubscribed) {
      final courseLabel = formatDisplayCourseName(
        currentClass?.localizedName(locale) ?? _selectedClassId ?? '',
      );
      final teacherLabel =
          currentTeacher?.localizedName(locale) ?? _selectedTeacherNo ?? '';
      final summaryText = teacherLabel.isNotEmpty
          ? '$courseLabel · $teacherLabel'
          : courseLabel;

      return Card(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.school_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  summaryText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: _handleDisconnectIrs,
                icon: const Icon(Icons.link_off_rounded, size: 16),
                label: Text(AppLocalizations.of(context).l10nAuto_5ab65111),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.errorContainer,
                  foregroundColor: theme.colorScheme.onErrorContainer,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.irsRealtimeSettings,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              // 自動連線狀態指示
              if (_isAutoConnecting && !_isRestoringSession)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_selectedClassId != null && _selectedTeacherNo != null)
                IrsConnectionBadge(
                  isConnected: _isConnected,
                  label: _isConnected
                      ? l10n.irsConnected
                      : (_isRestoringSession
                          ? l10n.irsConnecting
                          : l10n.irsDisconnected),
                  color: (_isConnected || _isRestoringSession)
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
                ),
            ],
          ),
          // 依手機時間與課表智慧推薦課程（受設定頁開關控制）
          if (ref.watch(irsSmartRecommendProvider)) ...[
            Builder(
              builder: (context) {
                final scheduleCourses = ref.watch(scheduleProvider).courses;
                final recommendations = recommendIrsCourses(
                  irsClasses: _classes,
                  scheduleCourses: scheduleCourses,
                );
                if (recommendations.isEmpty) {
                  return const SizedBox.shrink();
                }
                final colorScheme = Theme.of(context).colorScheme;
                final textTheme = Theme.of(context).textTheme;
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.irsSmartRecommendBanner,
                                style: textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: recommendations.map((rec) {
                            final isSelected =
                                _selectedClassId == rec.irsClass.id;
                            final isNow =
                                rec.status == IrsRecommendStatus.inProgress;
                            final subtitleParts = <String>[
                              rec.statusLabel,
                              if (rec.timeLabel.isNotEmpty) rec.timeLabel,
                              if (rec.scheduleCourse.classroom?.isNotEmpty == true)
                                rec.scheduleCourse.classroom!,
                            ];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Material(
                                color: isSelected
                                    ? colorScheme.primaryContainer
                                    : colorScheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => _onClassChanged(rec.irsClass.id),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.check_circle_rounded
                                              : (isNow
                                                  ? Icons.play_circle_filled_rounded
                                                  : Icons.schedule_rounded),
                                          size: 20,
                                          color: isSelected
                                              ? colorScheme.onPrimaryContainer
                                              : (isNow
                                                  ? colorScheme.primary
                                                  : colorScheme.onSurfaceVariant),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            '${formatDisplayCourseName(rec.irsClass.localizedName(Localizations.localeOf(context)))} · ${subtitleParts.join(' ')}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.labelLarge?.copyWith(
                                              color: isSelected
                                                  ? colorScheme.onPrimaryContainer
                                                  : colorScheme.onSurface,
                                              fontWeight: isNow || isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: isSelected
                                              ? colorScheme.onPrimaryContainer
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          // 課程選擇（防重複 ID、防 value 脫鉤，空清單時提供一鍵重新載入）
          Builder(
            builder: (context) {
              final locale = Localizations.localeOf(context);
              final uniqueClasses = _dedupeClasses(_classes);
              final validClassId =
                  uniqueClasses.any((c) => c.id == _selectedClassId)
                      ? _selectedClassId
                      : null;

              if (uniqueClasses.isEmpty) {
                return OutlinedButton.icon(
                  onPressed: _isLoadingClasses ? null : _loadClasses,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: _isLoadingClasses
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(
                    _isLoadingClasses
                        ? (AppLocalizations.of(context).l10nAuto_f059dd67)
                        : (AppLocalizations.of(context).l10nAuto_90e17999),
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                key: ValueKey<String>(
                  'irs_class_${uniqueClasses.length}_${validClassId ?? ''}',
                ),
                value: validClassId,
                isExpanded: true,
                items: uniqueClasses.map((c) {
                  return DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(
                      formatDisplayCourseName(c.localizedName(locale)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: _onClassChanged,
                decoration: InputDecoration(
                  labelText: l10n.irsSelectCourse,
                  prefixIcon: const Icon(Icons.school_outlined, size: 20),
                  suffixIcon: _isLoadingClasses
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
          if (currentClass != null &&
              ((currentClass.startTime?.isNotEmpty == true) ||
                  (currentClass.endTime?.isNotEmpty == true))) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                '${AppLocalizations.of(context).l10nAuto_cb5bcc55}${_formatTimeRange(currentClass.startTime ?? '', currentClass.endTime ?? '')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 老師選擇（防重複 ID、防 value 脫鉤，載入中顯示進度，失敗時可點擊重試）
          Builder(
            builder: (context) {
              final locale = Localizations.localeOf(context);
              final uniqueTeachers = _dedupeTeachers(_teachers);
              final validTeacherNo = uniqueTeachers
                      .any((t) => t.teacherNo == _selectedTeacherNo)
                  ? _selectedTeacherNo
                  : null;

              if (_selectedClassId != null &&
                  _selectedClassId!.isNotEmpty &&
                  uniqueTeachers.isEmpty &&
                  !_isLoadingTeachers) {
                return OutlinedButton.icon(
                  onPressed: () =>
                      _reloadTeachersForSelectedClass(_selectedClassId!),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(
                    AppLocalizations.of(context).l10nAuto_5f582762,
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                key: ValueKey<String>(
                  'irs_teacher_${_selectedClassId ?? ''}_${uniqueTeachers.length}_${validTeacherNo ?? ''}',
                ),
                value: validTeacherNo,
                isExpanded: true,
                items: uniqueTeachers.map((t) {
                  return DropdownMenuItem<String>(
                    value: t.teacherNo,
                    child: Text(
                      t.localizedName(locale),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged:
                    uniqueTeachers.isEmpty ? null : _onTeacherChanged,
                decoration: InputDecoration(
                  labelText: l10n.irsSelectTeacher,
                  prefixIcon: const Icon(Icons.person_outline, size: 20),
                  suffixIcon: _isLoadingTeachers
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        ],
      ),
      ),
    );
  }

}
