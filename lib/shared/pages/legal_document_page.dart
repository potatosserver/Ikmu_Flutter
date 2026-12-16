import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

enum LegalDocumentType {
  privacyPolicy,
  termsOfService,
}

class LegalDocumentPage extends StatefulWidget {
  const LegalDocumentPage({
    super.key,
    required this.type,
  });

  final LegalDocumentType type;

  @override
  State<LegalDocumentPage> createState() => _LegalDocumentPageState();
}

class _LegalDocumentPageState extends State<LegalDocumentPage> {
  static const String _rawBase =
      'https://raw.githubusercontent.com/potatosserver/Ikmu_Flutter/main';

  late bool _isEn;
  bool _initialized = false;
  bool _loading = true;
  String? _content;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _isEn = Localizations.localeOf(context).languageCode == 'en';
      _fetchDocument();
    }
  }

  String get _fileName {
    switch (widget.type) {
      case LegalDocumentType.privacyPolicy:
        return _isEn ? 'PRIVACY_POLICY_EN.md' : 'PRIVACY_POLICY.md';
      case LegalDocumentType.termsOfService:
        return _isEn ? 'TERMS_OF_SERVICE_EN.md' : 'TERMS_OF_SERVICE.md';
    }
  }

  String get _title {
    switch (widget.type) {
      case LegalDocumentType.privacyPolicy:
        return _isEn ? 'Privacy Policy' : '隱私權政策';
      case LegalDocumentType.termsOfService:
        return _isEn ? 'Terms of Service' : '服務條款';
    }
  }

  Future<void> _fetchDocument() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uri = Uri.parse('$_rawBase/$_fileName');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (!mounted) return;
      if (res.statusCode == 200 && res.body.trim().isNotEmpty) {
        setState(() {
          _content = res.body;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'HTTP ${res.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _toggleLanguage() {
    setState(() => _isEn = !_isEn);
    _fetchDocument();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          TextButton.icon(
            onPressed: _toggleLanguage,
            icon: const Icon(Icons.translate_rounded, size: 18),
            label: Text(_isEn ? '中文' : 'EN'),
          ),
          IconButton(
            onPressed: _fetchDocument,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: _isEn ? 'Refresh' : '重新整理',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 48,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isEn
                              ? 'Failed to load document from GitHub'
                              : '無法從 GitHub 載入文件',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _error!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _fetchDocument,
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(_isEn ? 'Retry' : '重試'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchDocument,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                    child: _MarkdownBody(markdown: _content ?? ''),
                  ),
                ),
    );
  }
}

class _MarkdownBody extends StatelessWidget {
  const _MarkdownBody({required this.markdown});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lines = markdown.replaceAll('\r\n', '\n').split('\n');
    final widgets = <Widget>[];

    int i = 0;
    while (i < lines.length) {
      final raw = lines[i];
      final trimmed = raw.trim();

      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      if (trimmed == '---' || trimmed == '***') {
        widgets.add(const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1),
        ));
        i++;
        continue;
      }

      if (trimmed.startsWith('### ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: _InlineText(
            trimmed.substring(4),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
        ));
        i++;
        continue;
      }

      if (trimmed.startsWith('## ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: _InlineText(
            trimmed.substring(3),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
        ));
        i++;
        continue;
      }

      if (trimmed.startsWith('# ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: _InlineText(
            trimmed.substring(2),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
        ));
        i++;
        continue;
      }

      // Markdown table
      if (trimmed.startsWith('|')) {
        final tableLines = <String>[];
        while (i < lines.length && lines[i].trim().startsWith('|')) {
          tableLines.add(lines[i].trim());
          i++;
        }
        widgets.add(_buildTable(context, tableLines));
        continue;
      }

      // Bullet list
      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 4, top: 4, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7, right: 10),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: _InlineText(
                  trimmed.substring(2),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.55,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ));
        i++;
        continue;
      }

      // Paragraph
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: _InlineText(
          trimmed,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: cs.onSurfaceVariant,
          ),
        ),
      ));
      i++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildTable(BuildContext context, List<String> tableLines) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rows = <List<String>>[];

    for (final line in tableLines) {
      final cells = line
          .split('|')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (cells.isEmpty) continue;
      final isSeparator =
          cells.every((c) => RegExp(r'^:?-{2,}:?$').hasMatch(c));
      if (!isSeparator) {
        rows.add(cells);
      }
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Table(
          border: TableBorder.symmetric(
            inside: BorderSide(
              color: cs.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          columnWidths: const {
            0: FlexColumnWidth(1.1),
            1: FlexColumnWidth(2.0),
          },
          children: [
            for (int r = 0; r < rows.length; r++)
              TableRow(
                decoration: r == 0
                    ? BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.45),
                      )
                    : null,
                children: [
                  for (final cell in rows[r])
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: _InlineText(
                        cell,
                        style: (r == 0
                                ? theme.textTheme.labelLarge
                                : theme.textTheme.bodySmall)
                            ?.copyWith(
                          fontWeight: r == 0 ? FontWeight.w700 : null,
                          color: r == 0 ? cs.onSurface : cs.onSurfaceVariant,
                          height: 1.45,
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

class _InlineText extends StatelessWidget {
  const _InlineText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'(\*\*.*?\*\*|`[^`]+`|\[[^\]]+\]\([^)]+\))');
    int last = 0;

    for (final m in pattern.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      final token = m.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(TextSpan(
          text: token.substring(2, token.length - 2),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ));
      } else if (token.startsWith('`') && token.endsWith('`')) {
        spans.add(TextSpan(
          text: ' ${token.substring(1, token.length - 1)} ',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: (style?.fontSize ?? 14) * 0.9,
            backgroundColor: cs.surfaceContainerHighest,
            color: cs.onSurface,
          ),
        ));
      } else if (token.startsWith('[')) {
        final linkMatch = RegExp(r'^\[([^\]]+)\]\(([^)]+)\)$').firstMatch(token);
        if (linkMatch != null) {
          spans.add(TextSpan(
            text: linkMatch.group(1),
            style: TextStyle(
              color: cs.primary,
              decoration: TextDecoration.underline,
            ),
          ));
        } else {
          spans.add(TextSpan(text: token));
        }
      }
      last = m.end;
    }

    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }

    return Text.rich(TextSpan(style: style, children: spans));
  }
}
