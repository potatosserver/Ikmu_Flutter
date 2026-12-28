import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../models/mail_models.dart';

/// 依寄件者位址穩定決定頭像背景色
Color mailAvatarColor(String seed, ColorScheme cs) {
  final palette = <Color>[
    cs.primary,
    const Color(0xFF0F766E),
    const Color(0xFF4338CA),
    const Color(0xFFB45309),
    const Color(0xFFBE185D),
    const Color(0xFF0369A1),
  ];
  return palette[seed.hashCode.abs() % palette.length];
}

/// 判斷附件是否為可於應用程式內預覽的圖片格式
bool isImageMailAttachment(MailAttachment attachment) {
  final lower = attachment.fileName.toLowerCase();
  return lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.webp') ||
      lower.endsWith('.gif') ||
      attachment.mimeType.startsWith('image/');
}

/// 清理附件檔名中的路徑分隔符號
String sanitizeAttachmentFileName(String fileName) =>
    fileName.replaceAll(RegExp(r'[/\\]'), '_');

/// 郵件詳細標頭列（寄件者／收件者／副本／日期）
class MailDetailHeaderRow extends StatelessWidget {
  const MailDetailHeaderRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value.isEmpty ? '-' : value,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurface),
          ),
        ),
      ],
    );
  }
}

/// 純文字檢視下的附件卡片
class MailAttachmentCard extends StatelessWidget {
  const MailAttachmentCard({
    required this.attachment,
    required this.downloadTooltip,
    required this.onTap,
    required this.onDownload,
    super.key,
  });

  final MailAttachment attachment;
  final String downloadTooltip;
  final VoidCallback onTap;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: cs.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.attach_file_rounded,
            color: cs.onPrimaryContainer,
          ),
        ),
        title: Text(
          attachment.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: attachment.formattedSize.isNotEmpty
            ? Text(attachment.formattedSize)
            : null,
        trailing: IconButton(
          icon: const Icon(Icons.download_rounded),
          tooltip: downloadTooltip,
          onPressed: onDownload,
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Gmail 風格郵件詳情頁底部動作列（回覆／全部回覆／轉寄）
class MailDetailBottomActionBar extends StatelessWidget {
  const MailDetailBottomActionBar({
    required this.onReply,
    required this.onReplyAll,
    required this.onForward,
    super.key,
  });

  final VoidCallback onReply;
  final VoidCallback onReplyAll;
  final VoidCallback onForward;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              height: 46,
              child: FilledButton.tonal(
                onPressed: onReply,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: Tooltip(
                  message: l10n.mailReplyAction,
                  child: const Icon(Icons.reply_rounded, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: FilledButton.tonalIcon(
                  onPressed: onReplyAll,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.reply_all_rounded, size: 18),
                  label: Text(
                    l10n.mailReplyAllAction,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: FilledButton.tonalIcon(
                  onPressed: onForward,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.forward_rounded, size: 18),
                  label: Text(
                    l10n.mailForwardAction,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
