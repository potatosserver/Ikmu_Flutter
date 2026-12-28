// 高醫全校課表目錄服務 (wac.kmu.edu.tw)
// 一次下載整個學期 CSV、在本機用 seqno 搜尋 → 補上「節次/星期/教室」
// 對齊 reference/kmucoursequery_wac.py

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../config/app_environment.dart';
import '../models/course_models.dart';

/// wac CSV 單筆 (key: CSV 表頭中文欄位)
class WacCatalogEntry {
  const WacCatalogEntry({
    required this.seqno,
    required this.year,
    required this.sem,
    required this.chineseco,
    required this.teacher,
    required this.weekday,
    required this.bcl,
    required this.ecl,
    required this.room,
    this.credit = 0.0,
  });

  factory WacCatalogEntry.fromCsv(Map<String, String> row) {
    String strip(String? v) {
      if (v == null) return '';
      // 移除 HTML span 標籤
      return v
          .replaceAll(RegExp('<[^>]+>'), '')
          .trim();
    }

    final creditStr = strip(row['學分數'] ?? row['學分']);

    return WacCatalogEntry(
      seqno: strip(row['開課序號']),
      year: strip(row['學年']),
      sem: strip(row['學期']),
      chineseco: strip(row['科目名稱']),
      teacher: strip(row['教師姓名']),
      weekday: strip(row['星期']),
      bcl: strip(row['節次']).toUpperCase(),
      ecl: strip(row['節次迄']).toUpperCase(),
      room: strip(row['教室']),
      credit: double.tryParse(creditStr) ?? 0.0,
    );
  }

  factory WacCatalogEntry.fromMap(Map<String, dynamic> m) => WacCatalogEntry(
        seqno: m['seqno'] as String? ?? '',
        year: m['year'] as String? ?? '',
        sem: m['sem'] as String? ?? '',
        chineseco: m['chineseco'] as String? ?? '',
        teacher: m['teacher'] as String? ?? '',
        weekday: m['weekday'] as String? ?? '',
        bcl: m['bcl'] as String? ?? '',
        ecl: m['ecl'] as String? ?? '',
        room: m['room'] as String? ?? '',
        credit: (m['credit'] as num?)?.toDouble() ?? 0.0,
      );

  final String seqno; // 開課序號 (對應 Course.seqno)
  final String year;
  final String sem;
  final String chineseco;
  final String teacher;
  final String weekday; // "1" ~ "6" (週一到週六)，可能為空
  final String bcl; // 起始節次 ("1" ~ "9" / "A" ~ "D")
  final String ecl; // 結束節次
  final String room;
  final double credit;

  /// 展開成節次清單 (對齊 Python get_period_range)
  List<String> get expandedPeriods => KmuPeriod.expandRange(bcl, ecl);

  /// 完整鍵 (用於 dedupe)
  String get uniqueKey => '$seqno|$weekday|$bcl|$ecl|$room';

  Map<String, dynamic> toMap() => {
        'seqno': seqno,
        'year': year,
        'sem': sem,
        'chineseco': chineseco,
        'teacher': teacher,
        'weekday': weekday,
        'bcl': bcl,
        'ecl': ecl,
        'room': room,
        'credit': credit,
      };
}

/// 高醫全校課表目錄
/// 用法：
///   final catalog = await WacCourseCatalog.load('114', '2');
///   for (final entry in catalog.findBySeqno('0001001')) { ... }
class WacCourseCatalog {

  factory WacCourseCatalog.fromJson(Map<String, dynamic> json) {
    final raw = (json['entries'] as List?) ?? const [];
    return WacCourseCatalog._(
      year: json['year'] as String? ?? '',
      sem: json['sem'] as String? ?? '',
      entries: raw
          .whereType<Map>()  // 接受 Map<dynamic, dynamic>
          .map((m) => WacCatalogEntry.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }
  WacCourseCatalog._({
    required this.year,
    required this.sem,
    required List<WacCatalogEntry> entries,
  }) : _entries = entries;

  final String year;
  final String sem;
  final List<WacCatalogEntry> _entries;

  /// 全部條目數
  int get length => _entries.length;

  /// 用 seqno 查詢對應的所有時段 (一門課可能多時段 / 跨多週天)
  List<WacCatalogEntry> findBySeqno(String seqno) {
    if (seqno.isEmpty) return const [];
    return _entries.where((e) => e.seqno == seqno).toList();
  }

  /// 將 CSV 內容解析為條目清單
  static List<WacCatalogEntry> _parseCsv(String csvText) {
    final lines = const LineSplitter().convert(csvText);
    if (lines.isEmpty) return [];

    final headers = _parseCsvLine(lines.first);
    final out = <WacCatalogEntry>[];
    final seen = <String>{};

    for (var i = 1; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;
      final fields = _parseCsvLine(line);
      if (fields.length != headers.length) continue;

      final row = <String, String>{};
      for (var j = 0; j < headers.length; j++) {
        row[headers[j]] = fields[j];
      }

      final entry = WacCatalogEntry.fromCsv(row);
      // 過濾：沒節次/沒星期的視為「無固定時段」(Block、實習...)
      // 仍保留條目但不會被加到課表格子上
      if (entry.bcl.isEmpty || entry.weekday.isEmpty) continue;

      final key = entry.uniqueKey;
      if (seen.add(key)) {
        out.add(entry);
      }
    }
    return out;
  }

  /// 簡易 CSV 行解析 (處理雙引號內逗號 / 雙引號跳脫)
  static List<String> _parseCsvLine(String line) {
    final result = <String>[];
    final buf = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(buf.toString());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    result.add(buf.toString());
    return result;
  }

  /// 從 wac.kmu.edu.tw 下載整個學期 CSV 並解析
  static Future<WacCourseCatalog> load(
    String year,
    String sem, {
    Dio? dio,
    Map<String, String>? cookieHeader,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    if (AppEnvironment.isWebSimulator) {
      return WacCourseCatalog._(year: year, sem: sem, entries: const []);
    }
    final client = dio ?? Dio();
    const url = 'https://wac.kmu.edu.tw/qur/qurq0006.php';

    final headers = <String, dynamic>{
      'Content-Type': 'application/x-www-form-urlencoded',
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
      'Referer': url,
      if (cookieHeader != null) ...cookieHeader,
    };

    // 先 GET 查詢頁取得最新的 csrf_token 與 Set-Cookie（WAC 改版後需帶入 csrf_token 才能匯出 CSV）
    String csrfToken = '';
    try {
      final getResp = await client.get<List<int>>(
        url,
        options: Options(
          headers: <String, dynamic>{
            'User-Agent': headers['User-Agent'],
            if (cookieHeader != null) ...cookieHeader,
          },
          responseType: ResponseType.bytes,
          sendTimeout: timeout,
          receiveTimeout: timeout,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final setCookies = getResp.headers.map['set-cookie'] ?? const <String>[];
      final cookieMap = <String, String>{};
      final existingCookie = headers['Cookie']?.toString() ?? '';
      for (final part in existingCookie.split(';')) {
        final idx = part.indexOf('=');
        if (idx > 0) {
          cookieMap[part.substring(0, idx).trim()] = part.substring(idx + 1).trim();
        }
      }
      for (final raw in setCookies) {
        final first = raw.split(';').first;
        final idx = first.indexOf('=');
        if (idx > 0) {
          cookieMap[first.substring(0, idx).trim()] = first.substring(idx + 1).trim();
        }
      }
      if (cookieMap.isNotEmpty) {
        headers['Cookie'] = cookieMap.entries.map((e) => '${e.key}=${e.value}').join('; ');
      }
      final getHtml = latin1.decode(getResp.data ?? const <int>[]);
      final csrfMatch = RegExp(
        'name=["\']csrf_token["\'][^>]*value=["\']([^"\']+)["\']',
        caseSensitive: false,
      ).firstMatch(getHtml);
      csrfToken = csrfMatch?.group(1) ?? cookieMap['csrf_token'] ?? '';
    } catch (_) {}

    final payload = StringBuffer(
      '_CD_SYEAR=$year&_CD_SEM=$sem&_CD_DEPTNO=&_CD_GRADE=%25'
      '&_CD_SEQNO=&_CD_CHINESECO=&_CD_TEA=&_CD_ROOMNO=&_CD_CSK=&_CD_CLWEEK='
      '&_CD_LANG=&_CD_OPENYN=Y',
    );
    final fields = [
      'SYEAR', 'SEM', 'SEQNO', 'DEPTNO', 'MASTER', 'SECNAM', 'ACADNO', 'CONO',
      'OPENYN', 'NETYN', 'CHOOSEMAN', 'GRADE', 'CLASSCODE', 'SECQTY',
      'CHINESECO', 'SM', 'CREDIT', 'CSK', 'TEAFNAM', 'COKIND', 'CLWEEK',
      'BCL', 'ECL', 'ROOMNO', 'RMK',
    ];
    for (final f in fields) {
      payload.write('&m_SQR_FD%5B%5D=$f');
    }
    payload.write(
      '&m_SQR_OD1=&m_SQR_OD2=&m_SQR_OD3=&m_SQR_OD4=&m_SQR_OD5='
      '&m_Action=%BF%E9%A5X%C2%B2%B3t%AA%ED%28csv%29'
      '&m_CurRec=0&m_UPDMode=&m_InSearch=&m_SearchSQL=&m_InsSussTime=0'
      '&_CD_EMIYN=&lang=zh',
    );
    if (csrfToken.isNotEmpty) {
      payload.write('&csrf_token=${Uri.encodeQueryComponent(csrfToken)}');
    }

    // Dio 對 String 會再做一次 encode，把 %25 變 %2525 → wac 回 HTML
    // 解法：用 FormData.fromMap 包成 raw form，並 disable URL encoding
    final response = await client.post<List<int>>(
      url,
      data: payload.toString(),
      options: Options(
        headers: headers,
        contentType: Headers.formUrlEncodedContentType,
        responseType: ResponseType.bytes,
        sendTimeout: timeout,
        receiveTimeout: timeout,
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    final rawBytes = response.data ?? <int>[];

    String text;
    try {
      text = utf8.decode(rawBytes, allowMalformed: false);
      if (text.startsWith('\uFEFF')) {
        text = text.substring(1);
      }
    } on FormatException {
      try {
        final decoded = await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
            .invokeMethod<String>('decodeCharset', <String, dynamic>{
          'bytes': Uint8List.fromList(rawBytes),
          'charset': 'Big5',
        });
        text = decoded ?? utf8.decode(rawBytes, allowMalformed: true);
      } catch (_) {
        text = utf8.decode(rawBytes, allowMalformed: true);
      }
    }

    final entries = _parseCsv(text);
    return WacCourseCatalog._(year: year, sem: sem, entries: entries);
  }

  /// 免登入公開 HTML 查詢：依開課序號清單並行查詢課表時段（取代需登入的 CSV 匯出）
  static Future<WacCourseCatalog> loadBySeqnos(
    String year,
    String sem,
    List<String> seqnos, {
    Dio? dio,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (AppEnvironment.isWebSimulator) {
      return WacCourseCatalog._(year: year, sem: sem, entries: const []);
    }
    final uniqueSeqnos = seqnos.map((s) => s.trim()).where((s) => s.isNotEmpty).toSet().toList();
    if (uniqueSeqnos.isEmpty) {
      return WacCourseCatalog._(year: year, sem: sem, entries: const []);
    }

    final client = dio ?? Dio();
    const url = 'https://wac.kmu.edu.tw/qur/qurq0006.php';
    final allEntries = <WacCatalogEntry>[];
    final seen = <String>{};

    const batchSize = 5;
    for (var i = 0; i < uniqueSeqnos.length; i += batchSize) {
      final batch = uniqueSeqnos.sublist(
        i,
        i + batchSize > uniqueSeqnos.length ? uniqueSeqnos.length : i + batchSize,
      );
      final results = await Future.wait(
        batch.map((seqno) async {
          try {
            final body = '_CD_SYEAR=$year&_CD_SEM=$sem&_CD_DEPTNO=&_CD_GRADE=%25'
                '&_CD_SEQNO=${Uri.encodeQueryComponent(seqno)}&_CD_CHINESECO=&_CD_TEA='
                '&_CD_ROOMNO=&_CD_CSK=&_CD_CLWEEK=&_CD_LANG=&_CD_OPENYN=Y'
                '&m_Action=%ACd%B8%DF&m_CurRec=0&lang=zh';
            final resp = await client.post<List<int>>(
              url,
              data: body,
              options: Options(
                headers: const {
                  'Content-Type': 'application/x-www-form-urlencoded',
                  'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
                },
                contentType: Headers.formUrlEncodedContentType,
                responseType: ResponseType.bytes,
                sendTimeout: timeout,
                receiveTimeout: timeout,
                validateStatus: (status) => status != null && status < 500,
              ),
            );
            final rawBytes = resp.data ?? const <int>[];
            if (rawBytes.isEmpty) return const <WacCatalogEntry>[];
            String html;
            try {
              html = await const MethodChannel('com.potatossever.ikmuplus/irs_monitor')
                      .invokeMethod<String>('decodeCharset', <String, dynamic>{
                    'bytes': Uint8List.fromList(rawBytes),
                    'charset': 'Big5',
                  }) ??
                  utf8.decode(rawBytes, allowMalformed: true);
            } catch (_) {
              html = utf8.decode(rawBytes, allowMalformed: true);
            }
            return _parseHtmlRows(html, year, sem, fallbackSeqno: seqno);
          } catch (_) {
            return const <WacCatalogEntry>[];
          }
        }),
      );
      for (final list in results) {
        for (final entry in list) {
          if (seen.add(entry.uniqueKey)) {
            allEntries.add(entry);
          }
        }
      }
    }

    return WacCourseCatalog._(year: year, sem: sem, entries: allEntries);
  }

  static List<WacCatalogEntry> _parseHtmlRows(
    String html,
    String year,
    String sem, {
    required String fallbackSeqno,
  }) {
    const weekdayMap = <String, String>{
      '一': '1',
      '二': '2',
      '三': '3',
      '四': '4',
      '五': '5',
      '六': '6',
    };
    final trRegex = RegExp(r'<tr[^>]*>([\s\S]*?)</tr>', caseSensitive: false);
    final tdRegex = RegExp(
      r'<td[^>]*data-label="([^"]+)"[^>]*>([\s\S]*?)</td>',
      caseSensitive: false,
    );
    final tagRegex = RegExp(r'<[^>]+>');

    final out = <WacCatalogEntry>[];
    String currentSeqno = fallbackSeqno;

    for (final trMatch in trRegex.allMatches(html)) {
      final rowHtml = trMatch.group(1) ?? '';
      if (rowHtml.contains('<input') || rowHtml.contains('<select')) {
        continue;
      }
      final cells = <String, String>{};
      for (final tdMatch in tdRegex.allMatches(rowHtml)) {
        final label = (tdMatch.group(1) ?? '').trim();
        final rawVal = tdMatch.group(2) ?? '';
        final cleanVal = rawVal
            .replaceAll(tagRegex, '')
            .replaceAll('&nbsp;', ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        cells[label] = cleanVal;
      }
      if (cells.isEmpty) continue;

      final rowSeqno = cells['開課序號'] ?? '';
      if (rowSeqno.isNotEmpty) {
        currentSeqno = rowSeqno;
      }
      if (currentSeqno.isEmpty) continue;

      final room = cells['教室'] ?? '';
      final credit = double.tryParse(cells['學分'] ?? cells['學分數'] ?? '') ?? 0.0;

      for (final entry in weekdayMap.entries) {
        final cellText = (cells[entry.key] ?? '').trim();
        if (cellText.isEmpty) continue;
        final parts = cellText.split(RegExp(r'[,/、\s]+'));
        for (final part in parts) {
          final p = part.trim().toUpperCase();
          if (p.isEmpty) continue;
          final range = p.split('-');
          final bcl = range.first.trim();
          final ecl = range.length > 1 ? range.last.trim() : bcl;
          if (bcl.isEmpty) continue;
          out.add(
            WacCatalogEntry(
              seqno: currentSeqno,
              year: year,
              sem: sem,
              chineseco: '',
              teacher: '',
              weekday: entry.value,
              bcl: bcl,
              ecl: ecl,
              room: room,
              credit: credit,
            ),
          );
        }
      }
    }
    return out;
  }

  /// 序列化為可寫入 Hive 的 Map (避免 List<WacCatalogEntry> 寫進 Hive)
  Map<String, dynamic> toJson() => {
        'year': year,
        'sem': sem,
        'entries': _entries.map((e) => e.toMap()).toList(),
      };
}
