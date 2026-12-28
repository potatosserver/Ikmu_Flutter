import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core.dart';
import '../../../core/l10n/app_localizations.dart';
import '../pages/calendar_page.dart' show resolveCalendarEventColor;

/// 事件詳細資訊頁面
class EventDetailPage extends ConsumerWidget {
  const EventDetailPage({required this.event, super.key});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = resolveCalendarEventColor(theme.colorScheme, event);
    final startTime = event.parsedStartTime != null
        ? DateFormat('HH:mm').format(event.parsedStartTime!)
        : null;
    final endTime = event.parsedEndTime != null
        ? DateFormat('HH:mm').format(event.parsedEndTime!)
        : null;
    final eventDate = event.eventDate;
    final dateStr = eventDate != null
        ? DateFormat('yyyy 年 M 月 d 日 EEEE', 'zh_TW').format(eventDate)
        : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_getEventTypeLabel(context, event.typeCode)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(
                    _getEventTypeLabel(context, event.typeCode),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              event.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).calendarBasicInfo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      Icons.calendar_today,
                      AppLocalizations.of(context).mailDateLabel,
                      dateStr,
                    ),
                    if (startTime != null || endTime != null)
                      _buildInfoRow(
                        context,
                        Icons.access_time,
                        AppLocalizations.of(context).calendarTime,
                        '${startTime ?? '--:--'} - ${endTime ?? '--:--'}',
                      ),
                    if (event.location != null && event.location!.isNotEmpty)
                      _buildInfoRow(
                        context,
                        Icons.location_on,
                        AppLocalizations.of(context).calendarLocation,
                        event.location!,
                      ),
                    if (event.typeName != null && event.typeName!.isNotEmpty)
                      _buildInfoRow(
                        context,
                        Icons.category,
                        AppLocalizations.of(context).calendarType,
                        event.typeName!,
                      ),
                    if (event.allDay)
                      _buildInfoRow(
                        context,
                        Icons.all_inclusive,
                        AppLocalizations.of(context).calendarAllDay,
                        AppLocalizations.of(context).calendarYes,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (event.info != null && event.info!.isNotEmpty ||
                event.extendedInfo != null && event.extendedInfo!.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).calendarDescription,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (event.info != null && event.info!.isNotEmpty) ...[
                        Text(
                          event.info!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (event.extendedInfo != null &&
                          event.extendedInfo!.isNotEmpty) ...[
                        Text(
                          event.extendedInfo!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).calendarSystemInfo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      Icons.fingerprint,
                      AppLocalizations.of(context).l10nUi_299874e1,
                      event.id,
                    ),
                    if (event.sequence != null)
                      _buildInfoRow(
                        context,
                        Icons.format_list_numbered,
                        AppLocalizations.of(context).calendarSerialNo,
                        event.sequence.toString(),
                      ),
                    if (event.color != null && event.color!.isNotEmpty)
                      _buildInfoRow(
                        context,
                        Icons.palette,
                        AppLocalizations.of(context).calendarColorCode,
                        event.color!,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  String _getEventTypeLabel(BuildContext context, String typeCode) {
    switch (typeCode) {
      case '1':
        return AppLocalizations.of(context).l10nUi_9d947ec4;
      case '2':
        return AppLocalizations.of(context).l10nUi_665dfc0c;
      case '3':
        return AppLocalizations.of(context).l10nUi_ee298bc6;
      case '4':
        return AppLocalizations.of(context).l10nUi_1bb8a985;
      case '5':
        return AppLocalizations.of(context).l10nUi_0d98c747;
      case 'EXAM':
        return AppLocalizations.of(context).l10nUi_f2e04981;
      case 'ASSIGNMENT':
        return AppLocalizations.of(context).calendarTypeAssignment;
      case 'MEETING':
        return AppLocalizations.of(context).calendarTypeMeeting;
      case 'HOLIDAY':
        return AppLocalizations.of(context).calendarTypeHoliday;
      default:
        return AppLocalizations.of(context).calendarTypeEvent;
    }
  }
}

