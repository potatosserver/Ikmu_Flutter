// 課務相關模型 (課表、成績)

import 'package:flutter/material.dart';
import 'common_models.dart';

/// Material 3 馬卡龍課程色組（支援淺色／深色雙模式高對比協調配色）
class MacaronColorPair {
  const MacaronColorPair({
    required this.lightBg,
    required this.lightFg,
    required this.lightBorder,
    required this.darkBg,
    required this.darkFg,
    required this.darkBorder,
  });

  final Color lightBg;
  final Color lightFg;
  final Color lightBorder;
  final Color darkBg;
  final Color darkFg;
  final Color darkBorder;

  Color backgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkBg : lightBg;

  Color foregroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkFg : lightFg;

  Color borderFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkBorder : lightBorder;
}

/// 20 種精心調校的 Material 3 柔和馬卡龍色系（色相均勻分布，深淺模式皆具高可讀性）
const List<MacaronColorPair> macaronColorPairs = [
  // 0 玫瑰粉 Rose
  MacaronColorPair(
    lightBg: Color(0xFFFFE4E8), lightFg: Color(0xFF5C1124), lightBorder: Color(0xFFF4B6C2),
    darkBg: Color(0xFF4A2530), darkFg: Color(0xFFFFD6DF), darkBorder: Color(0xFF7D4152),
  ),
  // 1 晴空藍 Sky
  MacaronColorPair(
    lightBg: Color(0xFFDCEEFF), lightFg: Color(0xFF0A325C), lightBorder: Color(0xFFA7D0F8),
    darkBg: Color(0xFF1F364D), darkFg: Color(0xFFCDE6FF), darkBorder: Color(0xFF3A5F85),
  ),
  // 2 薄荷綠 Mint
  MacaronColorPair(
    lightBg: Color(0xFFD9F7E6), lightFg: Color(0xFF0B4227), lightBorder: Color(0xFFA1E3BE),
    darkBg: Color(0xFF1D3E2E), darkFg: Color(0xFFC4F3D9), darkBorder: Color(0xFF356B50),
  ),
  // 3 蜜桃橘 Peach
  MacaronColorPair(
    lightBg: Color(0xFFFFE9D6), lightFg: Color(0xFF5C2B06), lightBorder: Color(0xFFF7C79E),
    darkBg: Color(0xFF4A2F1C), darkFg: Color(0xFFFFDEC2), darkBorder: Color(0xFF7D5234),
  ),
  // 4 薰衣草紫 Lavender
  MacaronColorPair(
    lightBg: Color(0xFFECE3FF), lightFg: Color(0xFF331966), lightBorder: Color(0xFFC9B5F5),
    darkBg: Color(0xFF33264F), darkFg: Color(0xFFE3D6FF), darkBorder: Color(0xFF5A4585),
  ),
  // 5 奶油黃 Butter
  MacaronColorPair(
    lightBg: Color(0xFFFFF4CC), lightFg: Color(0xFF523C00), lightBorder: Color(0xFFF0DA86),
    darkBg: Color(0xFF473B18), darkFg: Color(0xFFFFEBA8), darkBorder: Color(0xFF78652B),
  ),
  // 6 湖水青 Aqua
  MacaronColorPair(
    lightBg: Color(0xFFD6F5F7), lightFg: Color(0xFF073E45), lightBorder: Color(0xFF9BE0E6),
    darkBg: Color(0xFF1A3D42), darkFg: Color(0xFFC2F0F5), darkBorder: Color(0xFF316A73),
  ),
  // 7 櫻花粉 Sakura
  MacaronColorPair(
    lightBg: Color(0xFFFCE2F6), lightFg: Color(0xFF59144A), lightBorder: Color(0xFFECB2DF),
    darkBg: Color(0xFF472440), darkFg: Color(0xFFFAD2F1), darkBorder: Color(0xFF78406C),
  ),
  // 8 開心果綠 Pistachio
  MacaronColorPair(
    lightBg: Color(0xFFE9F7D4), lightFg: Color(0xFF284208), lightBorder: Color(0xFFC6E39B),
    darkBg: Color(0xFF2F3E1D), darkFg: Color(0xFFDEF2BF), darkBorder: Color(0xFF536B35),
  ),
  // 9 矢車菊藍 Periwinkle
  MacaronColorPair(
    lightBg: Color(0xFFE0E6FF), lightFg: Color(0xFF172766), lightBorder: Color(0xFFB3C0F7),
    darkBg: Color(0xFF242D4F), darkFg: Color(0xFFD4DDFF), darkBorder: Color(0xFF415187),
  ),
  // 10 珊瑚杏 Coral
  MacaronColorPair(
    lightBg: Color(0xFFFFE2DB), lightFg: Color(0xFF5E1D12), lightBorder: Color(0xFFF7B8A8),
    darkBg: Color(0xFF4D2720), darkFg: Color(0xFFFFD4C9), darkBorder: Color(0xFF82463A),
  ),
  // 11 鼠尾草綠 Sage
  MacaronColorPair(
    lightBg: Color(0xFFE1EFE6), lightFg: Color(0xFF1B3D29), lightBorder: Color(0xFFB4D4C0),
    darkBg: Color(0xFF24382D), darkFg: Color(0xFFD0E8D9), darkBorder: Color(0xFF416350),
  ),
  // 12 紫丁香 Lilac
  MacaronColorPair(
    lightBg: Color(0xFFF2E2FA), lightFg: Color(0xFF43165C), lightBorder: Color(0xFFD8B2EC),
    darkBg: Color(0xFF3C254A), darkFg: Color(0xFFECD2FA), darkBorder: Color(0xFF67427D),
  ),
  // 13 奶茶杏 MilkTea
  MacaronColorPair(
    lightBg: Color(0xFFF5E8DA), lightFg: Color(0xFF4D3115), lightBorder: Color(0xFFDDC2A6),
    darkBg: Color(0xFF403123), darkFg: Color(0xFFF0DFCE), darkBorder: Color(0xFF6E553E),
  ),
  // 14 冰川藍 Glacier
  MacaronColorPair(
    lightBg: Color(0xFFDDF1FA), lightFg: Color(0xFF0C384F), lightBorder: Color(0xFFA8D7EC),
    darkBg: Color(0xFF1E3745), darkFg: Color(0xFFCEEAF7), darkBorder: Color(0xFF366078),
  ),
  // 15 檸檬綠 Lime
  MacaronColorPair(
    lightBg: Color(0xFFF3F7D0), lightFg: Color(0xFF3C4206), lightBorder: Color(0xFFDAE394),
    darkBg: Color(0xFF3B3E1C), darkFg: Color(0xFFECF2BA), darkBorder: Color(0xFF666B33),
  ),
  // 16 莓果粉 Berry
  MacaronColorPair(
    lightBg: Color(0xFFFBE1EA), lightFg: Color(0xFF5E1232), lightBorder: Color(0xFFEDB0C7),
    darkBg: Color(0xFF4A2233), darkFg: Color(0xFFFAD0E0), darkBorder: Color(0xFF7D3D58),
  ),
  // 17 碧玉青 Jade
  MacaronColorPair(
    lightBg: Color(0xFFD6F5EC), lightFg: Color(0xFF084033), lightBorder: Color(0xFF9BE0CE),
    darkBg: Color(0xFF1B3D35), darkFg: Color(0xFFC2F2E5), darkBorder: Color(0xFF326B5E),
  ),
  // 18 杏仁橘 Apricot
  MacaronColorPair(
    lightBg: Color(0xFFFFEBD9), lightFg: Color(0xFF59310C), lightBorder: Color(0xFFF5CCA6),
    darkBg: Color(0xFF47321E), darkFg: Color(0xFFFFE2C7), darkBorder: Color(0xFF7A5737),
  ),
  // 19 霧藍灰 MistBlue
  MacaronColorPair(
    lightBg: Color(0xFFE3ECF5), lightFg: Color(0xFF1C324A), lightBorder: Color(0xFFB8CCE0),
    darkBg: Color(0xFF263340), darkFg: Color(0xFFD6E4F2), darkBorder: Color(0xFF445A70),
  ),
];

/// 相容舊版公開常數：20 種固定馬卡龍色系（淺色背景）
final List<Color> macaronColors =
    macaronColorPairs.map((p) => p.lightBg).toList(growable: false);

/// 正規化課程名稱作為配色去重鍵（同名同課一定同色，不同課盡可能零重複）
String normalizeCourseColorKey(Course course) {
  final trimmed = course.name.trim();
  if (trimmed.isNotEmpty) return trimmed;
  return course.id;
}

/// 為課程列表分配不重複的馬卡龍色索引（0..19）
/// - 相同課程名稱獲得相同索引
/// - 最多 20 門不同課程保證 100% 零重複（採用互質步長 + 線性探測）
/// - 依排序後的課程名稱穩定分配，不隨 API 順序跳動
Map<String, int> allocateCourseMacaronColors(List<Course> courses) {
  final paletteLen = macaronColorPairs.length;
  final colorAssignments = <String, int>{};
  final usedIndices = <int>{};
  final uniqueKeys = <String>{};

  for (final course in courses) {
    uniqueKeys.add(normalizeCourseColorKey(course));
  }
  final sortedKeys = uniqueKeys.toList()..sort();

  for (int i = 0; i < sortedKeys.length; i++) {
    final key = sortedKeys[i];
    // 7 與 20 互質，讓相鄰排序課程色相拉開；若超過 20 門課才允許循環復用
    final baseIndex = (i * 7 + 3) % paletteLen;
    int chosen = baseIndex;
    if (usedIndices.length < paletteLen) {
      for (int probe = 0; probe < paletteLen; probe++) {
        final candidate = (baseIndex + probe) % paletteLen;
        if (!usedIndices.contains(candidate)) {
          chosen = candidate;
          break;
        }
      }
      usedIndices.add(chosen);
    }
    colorAssignments[key] = chosen;
  }

  return colorAssignments;
}

/// 取得指定課程的 Material 3 馬卡龍色組
MacaronColorPair resolveCourseMacaronPair(
  Course course,
  Map<String, int> colorAssignments,
) {
  final key = normalizeCourseColorKey(course);
  final index = colorAssignments[key] ??
      (key.codeUnits.fold<int>(0, (a, b) => a + b) % macaronColorPairs.length);
  return macaronColorPairs[index % macaronColorPairs.length];
}


/// 高醫節次對照表 (對齊 reference/kmucoursequency_wac.py PERIOD_MAP)
/// 1~9 為日間，A~D 為夜間
class KmuPeriod {
  const KmuPeriod(this.code, this.timeRange);
  final String code;
  final String timeRange;

  static const List<KmuPeriod> all = [
    KmuPeriod('1', '08:10-09:00'),
    KmuPeriod('2', '09:10-10:00'),
    KmuPeriod('3', '10:10-11:00'),
    KmuPeriod('4', '11:10-12:00'),
    KmuPeriod('5', '13:10-14:00'),
    KmuPeriod('6', '14:10-15:00'),
    KmuPeriod('7', '15:10-16:00'),
    KmuPeriod('8', '16:10-17:00'),
    KmuPeriod('9', '17:10-18:00'),
    KmuPeriod('A', '18:10-19:00'),
    KmuPeriod('B', '19:10-20:00'),
    KmuPeriod('C', '20:10-21:00'),
    KmuPeriod('D', '21:10-22:00'),
  ];

  /// 節次代碼 → 該節起始時間 HH:mm
  static String? startTimeOf(String code) {
    for (final p in all) {
      if (p.code == code) return p.timeRange.split('-').first;
    }
    return null;
  }

  /// 節次代碼 → 該節結束時間 HH:mm
  static String? endTimeOf(String code) {
    for (final p in all) {
      if (p.code == code) return p.timeRange.split('-').last;
    }
    return null;
  }

  /// 起始節次 + 結束節次 → 連續節次代碼清單 (對齊 Python get_period_range)
  static List<String> expandRange(String? bcl, String? ecl) {
    if (bcl == null || bcl.isEmpty) return const [];
    final keys = all.map((p) => p.code).toList();
    final upperBcl = bcl.toUpperCase();
    // 若只有單一節次 (無範圍)，直接回傳該節次
    if (ecl == null || ecl.isEmpty || upperBcl == ecl.toUpperCase()) {
      final idx = keys.indexOf(upperBcl);
      return idx >= 0 ? [bcl] : [bcl];
    }
    final upperEcl = ecl.toUpperCase();
    final i1 = keys.indexOf(upperBcl);
    final i2 = keys.indexOf(upperEcl);
    if (i1 < 0 || i2 < 0) return [bcl];
    if (i1 > i2) return [bcl];
    return keys.sublist(i1, i2 + 1);
  }
}

/// 課程基本資訊
class Course {
  const Course({
    required this.id,
    required this.name,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.startWeek,
    required this.endWeek,
    required this.credit,
    this.teacher,
    this.classroom,
    this.building,
    this.weeks,
    this.type,
    this.color,
    this.department,
    this.semester,
    // Python API 詳細欄位
    this.cm,
    this.cono,
    this.deptnam,
    this.edeptnam,
    this.englishco,
    this.esm,
    this.ecsk,
    this.furcm,
    this.grade,
    this.mteafno,
    this.noryn,
    this.pid,
    this.secnam,
    this.secqty,
    this.sm,
    this.teafenam,
    this.teafnam,
    this.textbook,
    this.xdeptno,
    this.seqno,
    // 高醫 wac CSV 節次欄位 (從 qurq0006.php 取得)
    this.periodCode,
    this.periods = const [],
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    // 同時支援原生 API 欄位與本機快取 toJson() 欄位 (確保快取 Round-Trip 不失真)
    final rawId = json['id']?.toString().trim() ?? '';
    final year = json['year']?.toString() ?? '0';
    final sem = json['sem']?.toString() ?? '0';
    final seqno = json['seqno']?.toString().trim() ?? '';
    final id = rawId.isNotEmpty ? rawId : '$year-$sem-$seqno';

    final chineseco = json['chineseco']?.toString().trim() ?? '';
    final englishco = json['englishco']?.toString().trim() ?? '';
    final cachedName = json['name']?.toString().trim() ?? '';
    final name = chineseco.isNotEmpty
        ? chineseco
        : (cachedName.isNotEmpty ? cachedName : englishco);

    // 星期幾：優先讀取本機快取 weekday (1-7)，再解析 API wk (0=Sunday, 1-6=Mon-Sat)
    final wkStr = json['wk']?.toString().trim() ??
        json['weeks']?.toString().trim() ??
        '';
    int weekday = 1;
    final cachedWeekday = json['weekday'];
    if (cachedWeekday is num && cachedWeekday >= 1 && cachedWeekday <= 7) {
      weekday = cachedWeekday.toInt();
    } else if (cachedWeekday is String) {
      final parsed = int.tryParse(cachedWeekday.trim());
      if (parsed != null && parsed >= 1 && parsed <= 7) {
        weekday = parsed;
      }
    } else if (wkStr.isNotEmpty && wkStr != '0' && wkStr != 'null') {
      final firstWk = wkStr.split(',').first.trim();
      final pyWk = int.tryParse(firstWk) ?? 1;
      weekday = pyWk == 0 ? 7 : pyWk;
    }

    // wac CSV 節次欄位 (從 qurq0006.php join 進來)
    final periodCodeRaw = json['periodCode']?.toString().trim();
    final periodsRaw = json['periods'];
    List<String> periods;
    if (periodsRaw is List) {
      periods = periodsRaw.map((e) => e.toString()).toList();
    } else if (periodCodeRaw != null && periodCodeRaw.isNotEmpty) {
      final expanded = KmuPeriod.expandRange(periodCodeRaw, null);
      periods = expanded.isNotEmpty ? expanded : [periodCodeRaw];
    } else {
      periods = <String>[];
    }

    // 從第一節推導上課時間 (若無 periods 則優先保留快取 startTime/endTime)
    final cachedStart = json['startTime']?.toString().trim();
    final cachedEnd = json['endTime']?.toString().trim();
    String startTime;
    String endTime;
    if (periods.isNotEmpty) {
      startTime = KmuPeriod.startTimeOf(periods.first) ??
          (cachedStart != null && cachedStart.isNotEmpty ? cachedStart : '08:00');
      final lastPeriod = periods.last;
      endTime = KmuPeriod.endTimeOf(lastPeriod) ??
          (cachedEnd != null && cachedEnd.isNotEmpty ? cachedEnd : '08:50');
    } else {
      startTime = (cachedStart != null && cachedStart.isNotEmpty) ? cachedStart : '08:00';
      endTime = (cachedEnd != null && cachedEnd.isNotEmpty) ? cachedEnd : '08:50';
    }

    // credit 可能是字串或數字 (Python API: "0", "2", "3" 或 0/2/3)
    final creditRaw = json['credit'];
    double credit = 0.0;
    if (creditRaw is num) {
      credit = creditRaw.toDouble();
    } else if (creditRaw is String) {
      credit = double.tryParse(creditRaw) ?? 0.0;
    }

    // sm: 必修/選修/通識 -> type (若快取已帶 type 則保留)
    final sm = json['sm']?.toString() ?? '';
    final cachedType = json['type']?.toString().trim();
    final type = (cachedType != null && cachedType.isNotEmpty)
        ? cachedType
        : sm.contains('必修')
            ? 'required'
            : sm.contains('選修')
                ? 'elective'
                : sm.contains('通識')
                    ? 'general'
                    : 'other';

    // 學期
    final cachedSemester = json['semester']?.toString().trim();
    final semester = (cachedSemester != null && cachedSemester.isNotEmpty)
        ? cachedSemester
        : '$year-$sem';

    // 課程色碼
    final cachedColor = json['color']?.toString().trim();
    final hash = name.codeUnits.fold(0, (a, b) => a + b);
    final colorIndex = hash % macaronColorPairs.length;
    final argb = macaronColorPairs[colorIndex].lightBg.toARGB32();
    final color = (cachedColor != null && cachedColor.isNotEmpty)
        ? cachedColor
        : '#${argb.toRadixString(16).padLeft(8, '0').substring(2)}';

    final startWeekRaw = json['startWeek'];
    final endWeekRaw = json['endWeek'];

    return Course(
      id: id,
      name: name,
      weekday: weekday,
      startTime: startTime,
      endTime: endTime,
      startWeek: startWeekRaw is num ? startWeekRaw.toInt() : 1,
      endWeek: endWeekRaw is num ? endWeekRaw.toInt() : 18,
      credit: credit,
      teacher: json['teacherName']?.toString() ??
          json['teacher']?.toString() ??
          json['teafnam']?.toString(),
      classroom: json['roomNo']?.toString() ?? json['classroom']?.toString(),
      building: json['building']?.toString(),
      weeks: wkStr.isNotEmpty ? wkStr : null,
      type: type,
      color: color,
      department: json['csk']?.toString() ?? json['department']?.toString(),
      semester: semester,
      // Python API 詳細欄位
      cm: json['cm']?.toString(),
      cono: json['cono']?.toString(),
      deptnam: json['deptnam']?.toString(),
      edeptnam: json['edeptnam']?.toString(),
      englishco: englishco.isNotEmpty ? englishco : null,
      esm: json['esm']?.toString(),
      ecsk: json['ecsk']?.toString(),
      furcm: json['furcm']?.toString(),
      grade: json['grade']?.toString(),
      mteafno: json['mteafno']?.toString(),
      noryn: json['noryn']?.toString(),
      pid: json['pid']?.toString(),
      secnam: json['secnam']?.toString(),
      secqty: json['secqty']?.toString(),
      sm: sm.isNotEmpty ? sm : null,
      teafenam: json['teafenam']?.toString(),
      teafnam: json['teafnam']?.toString(),
      textbook: json['textbook']?.toString(),
      xdeptno: json['xdeptno']?.toString(),
      seqno: seqno.isNotEmpty ? seqno : null,
      periodCode: periodCodeRaw != null && periodCodeRaw.isNotEmpty ? periodCodeRaw : null,
      periods: periods,
    );
  }

  final String id;
  final String name;
  final int weekday;
  final String startTime;
  final String endTime;
  final int startWeek;
  final int endWeek;
  final double credit;
  final String? teacher;
  final String? classroom;
  final String? building;
  final String? weeks;
  final String? type;
  final String? color;
  final String? department;
  final String? semester;
  // Python API 詳細欄位
  final String? cm;
  final String? cono;
  final String? deptnam;
  final String? edeptnam;
  final String? englishco;
  final String? esm;
  final String? ecsk;
  final String? furcm;
  final String? grade;
  final String? mteafno;
  final String? noryn;
  final String? pid;
  final String? secnam;
  final String? secqty;
  final String? sm;
  final String? teafenam;
  final String? teafnam;
  final String? textbook;
  final String? xdeptno;
  final String? seqno;
  // 高醫 wac CSV 節次欄位 (從 qurq0006.php 取得)
  final String? periodCode;
  final List<String> periods;

  /// 是否具備有效的課程名稱（過濾學校系統 Bug 產生的無名稱空殼課程）
  bool get hasValidName =>
      name.trim().isNotEmpty || (englishco?.trim().isNotEmpty ?? false);

  /// 是否具備實際排定的實體上課時段（排除未排節次的課程，避免誤套預設週一 08:00-08:50）
  bool get hasScheduledTime =>
      hasValidName && periods.isNotEmpty && weekday >= 1 && weekday <= 7;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'weekday': weekday,
      'startTime': startTime,
      'endTime': endTime,
      'startWeek': startWeek,
      'endWeek': endWeek,
      'credit': credit,
      'teacher': teacher,
      'classroom': classroom,
      'building': building,
      'weeks': weeks,
      'type': type,
      'color': color,
      'department': department,
      'semester': semester,
      'cm': cm,
      'cono': cono,
      'deptnam': deptnam,
      'edeptnam': edeptnam,
      'englishco': englishco,
      'esm': esm,
      'ecsk': ecsk,
      'furcm': furcm,
      'grade': grade,
      'mteafno': mteafno,
      'noryn': noryn,
      'pid': pid,
      'secnam': secnam,
      'secqty': secqty,
      'sm': sm,
      'teafenam': teafenam,
      'teafnam': teafnam,
      'textbook': textbook,
      'xdeptno': xdeptno,
      'seqno': seqno,
      'periodCode': periodCode,
      'periods': periods,
      // 新增：保存 year/sem 供 WAC 目錄下載使用
      'year': id.split('-').isNotEmpty ? id.split('-')[0] : '',
      'sem': id.split('-').length > 1 ? id.split('-')[1] : '',
    };
  }

  Course copyWith({
    String? id,
    String? name,
    int? weekday,
    String? startTime,
    String? endTime,
    int? startWeek,
    int? endWeek,
    double? credit,
    String? teacher,
    String? classroom,
    String? building,
    String? weeks,
    String? type,
    String? color,
    String? department,
    String? semester,
    String? cm,
    String? cono,
    String? deptnam,
    String? edeptnam,
    String? englishco,
    String? esm,
    String? ecsk,
    String? furcm,
    String? grade,
    String? mteafno,
    String? noryn,
    String? pid,
    String? secnam,
    String? secqty,
    String? sm,
    String? teafenam,
    String? teafnam,
    String? textbook,
    String? xdeptno,
    String? seqno,
    String? periodCode,
    List<String>? periods,
  }) {
    return Course(
      id: id ?? this.id,
      name: name ?? this.name,
      weekday: weekday ?? this.weekday,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startWeek: startWeek ?? this.startWeek,
      endWeek: endWeek ?? this.endWeek,
      credit: credit ?? this.credit,
      teacher: teacher ?? this.teacher,
      classroom: classroom ?? this.classroom,
      building: building ?? this.building,
      weeks: weeks ?? this.weeks,
      type: type ?? this.type,
      color: color ?? this.color,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      cm: cm ?? this.cm,
      cono: cono ?? this.cono,
      deptnam: deptnam ?? this.deptnam,
      edeptnam: edeptnam ?? this.edeptnam,
      englishco: englishco ?? this.englishco,
      esm: esm ?? this.esm,
      ecsk: ecsk ?? this.ecsk,
      furcm: furcm ?? this.furcm,
      grade: grade ?? this.grade,
      mteafno: mteafno ?? this.mteafno,
      noryn: noryn ?? this.noryn,
      pid: pid ?? this.pid,
      secnam: secnam ?? this.secnam,
      secqty: secqty ?? this.secqty,
      sm: sm ?? this.sm,
      teafenam: teafenam ?? this.teafenam,
      teafnam: teafnam ?? this.teafnam,
      textbook: textbook ?? this.textbook,
      xdeptno: xdeptno ?? this.xdeptno,
      seqno: seqno ?? this.seqno,
      periodCode: periodCode ?? this.periodCode,
      periods: periods ?? this.periods,
    );
  }
}

/// 將高醫 API 常見的中英合併姓名（如 "陳朝政 Chen Chao-Cheng"、"陳朝政(Chen Chao-Cheng)"）
/// 依目前語系拆分為純英文或純中文顯示；若僅有單一語言則原樣回傳。
String formatLocalizedPersonName({
  required Locale locale,
  String? zhName,
  String? enName,
}) {
  final zhRaw = zhName?.trim() ?? '';
  final enRaw = enName?.trim() ?? '';
  final cjkReg = RegExp(r'[\u4E00-\u9FFF\u3400-\u4DBF\uF900-\uFAFF]');
  final latinReg = RegExp(r'[A-Za-z]');

  String extractEnglish(String raw) {
    if (!latinReg.hasMatch(raw)) return '';
    // 移除中文字元與常見括號／分隔符，僅保留英文姓名
    var cleaned = raw
        .replaceAll(RegExp(r'[\u4E00-\u9FFF\u3400-\u4DBF\uF900-\uFAFF]+'), ' ')
        .replaceAll(RegExp(r'[()（）\[\]【】/|｜]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    cleaned = cleaned.replaceAll(RegExp(r'^[-,.:;·・\s]+|[-,.:;·・\s]+$'), '').trim();
    return cleaned;
  }

  String extractChinese(String raw) {
    if (!cjkReg.hasMatch(raw)) return '';
    // 若同時含中英文，移除英文字母與括號後的中文部分
    if (latinReg.hasMatch(raw)) {
      var cleaned = raw
          .replaceAll(RegExp(r'[A-Za-z][A-Za-z0-9\s\-\.,()（）]*'), ' ')
          .replaceAll(RegExp(r'[()（）\[\]【】/|｜]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (cleaned.isNotEmpty) return cleaned;
    }
    return raw;
  }

  if (locale.languageCode == 'en') {
    for (final candidate in <String>[enRaw, zhRaw]) {
      if (candidate.isEmpty) continue;
      final enOnly = extractEnglish(candidate);
      if (enOnly.isNotEmpty) return enOnly;
    }
    return enRaw.isNotEmpty ? enRaw : zhRaw;
  }

  for (final candidate in <String>[zhRaw, enRaw]) {
    if (candidate.isEmpty) continue;
    final zhOnly = extractChinese(candidate);
    if (zhOnly.isNotEmpty) return zhOnly;
  }
  return zhRaw.isNotEmpty ? zhRaw : enRaw;
}

/// Course 擴展方法
extension CourseExtension on Course {
  /// 依目前語系回傳課程名稱（英文語系優先使用 englishco，若為空則回退中文）
  String localizedName(Locale locale) {
    if (locale.languageCode == 'en') {
      final en = englishco?.trim();
      if (en != null && en.isNotEmpty) return en;
    }
    return name;
  }

  /// 依目前語系回傳授課教師姓名（自動拆分高醫 API 中英合併字串，英文只顯示英文、中文只顯示中文）
  String? localizedTeacher(Locale locale) {
    final formatted = formatLocalizedPersonName(
      locale: locale,
      zhName: teafnam ?? teacher,
      enName: teafenam,
    );
    return formatted.isNotEmpty ? formatted : null;
  }

  /// 依目前語系回傳開課系所名稱
  String? localizedDepartment(Locale locale) {
    if (locale.languageCode == 'en') {
      final en = edeptnam?.trim();
      if (en != null && en.isNotEmpty) return en;
    }
    return deptnam ?? department;
  }

  /// 依目前語系回傳必選修別
  String? localizedRequirement(Locale locale) {
    if (locale.languageCode == 'en') {
      final en = esm?.trim();
      if (en != null && en.isNotEmpty) return en;
    }
    return sm;
  }

  /// 依目前語系回傳課程類別
  String? localizedCategory(Locale locale) {
    if (locale.languageCode == 'en') {
      final en = ecsk?.trim();
      if (en != null && en.isNotEmpty) return en;
    }
    return department;
  }

  /// 解析開始時間
  DateTime? get parsedStartTime {
    try {
      final parts = startTime.split(':');
      return DateTime.now().copyWith(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (_) { return null; }
  }

  /// 解析結束時間
  DateTime? get parsedEndTime {
    try {
      final parts = endTime.split(':');
      return DateTime.now().copyWith(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (_) { return null; }
  }

  /// 週數列表
  List<int> get weekList {
    if (weeks == null || weeks!.isEmpty) {
      return List.generate(endWeek - startWeek + 1, (i) => startWeek + i);
    }
    // 解析 "1-18" 或 "1,3,5" 格式
    final result = <int>[];
    for (final part in weeks!.split(',')) {
      if (part.contains('-')) {
        final range = part.split('-');
        final start = int.tryParse(range[0]) ?? startWeek;
        final end = int.tryParse(range[1]) ?? endWeek;
        result.addAll(List.generate(end - start + 1, (i) => start + i));
      } else {
        final w = int.tryParse(part);
        if (w != null) result.add(w);
      }
    }
    return result;
  }

  /// 持續時間 (分鐘)
  int get durationMinutes {
    final start = parsedStartTime;
    final end = parsedEndTime;
    if (start == null || end == null) return 0;
    return end.difference(start).inMinutes;
  }
}

/// 課表回應
class MyScheduleResponse {
  const MyScheduleResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MyScheduleResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    ScheduleData? scheduleData;

    if (data is Map<String, dynamic>) {
      // 標準格式：data 已經是 ScheduleData 結構
      scheduleData = ScheduleData.fromJson(data);
    } else if (data is List) {
      // Python API: data 是 List<課堂>（自動過濾學校系統 Bug 產生的無名稱空殼課程）
      final courses = data
          .whereType<Map<String, dynamic>>()
          .map(Course.fromJson)
          .where((c) => c.hasValidName)
          .toList();
      String? semester;
      if (courses.isNotEmpty) {
        final first = courses.first;
        final parts = first.id.split('-');
        semester = '${parts[0]}-${parts[1]}'; // year-sem
      }
      scheduleData = ScheduleData(
        courses: courses,
        semester: semester,
      );
    }

    return MyScheduleResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: scheduleData,
    );
  }

  final bool success;
  final String message;
  final ScheduleData? data;

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

/// 課表資料
/// Python API 回傳 items 是 List<課堂>，但前端期望有 courses/semester 欄位
class ScheduleData {
  const ScheduleData({
    this.courses = const [],
    this.semester,
    this.totalCredits,
  });

  factory ScheduleData.fromJson(Map<String, dynamic> json) {
    // Python API: items 是 List<課堂>，需要轉成 Course
    final List<Course> courses = [];
    String? semester;

    // 處理兩種格式：
    // 1. data 是 List (Python items 直接對應)
    // 2. data 是 Map 包含 courses 欄位
    final dynamic items = json is List ? json : (json['courses'] as List?);

    if (items != null && items is List) {
      for (final item in items) {
        if (item is Map) {  // 接受 Map<dynamic, dynamic>
          final course = Course.fromJson(Map<String, dynamic>.from(item));
          if (course.hasValidName) {
            courses.add(course);
          }
        }
      }
    }

    // 從第一門課程取得學期 (year-sem 格式，不是 year-sem-seqno)
    if (courses.isNotEmpty) {
      final first = courses.first;
      semester = first.id.split('-').take(2).join('-');
    } else if (json['semester'] is String) {
      semester = json['semester'] as String?;
    }

    return ScheduleData(
      courses: courses,
      semester: semester,
      totalCredits: (json['totalCredits'] as num?)?.toDouble(),
    );
  }

  final List<Course> courses;
  final String? semester;
  final double? totalCredits;

  Map<String, dynamic> toJson() {
    return {
      'courses': courses.map((e) => e.toJson()).toList(),
      'semester': semester,
      'totalCredits': totalCredits,
    };
  }

  ScheduleData copyWith({
    List<Course>? courses,
    String? semester,
    double? totalCredits,
  }) {
    return ScheduleData(
      courses: courses ?? this.courses,
      semester: semester ?? this.semester,
      totalCredits: totalCredits ?? this.totalCredits,
    );
  }
}

/// 成績單科目
/// Python API 欄位: courseCode, credit, score, grade, rank, totalStudents, average,
/// midterm, finalExam, homework, attendance, other, teacher, semester, type, department
class ScoreSubject {
  const ScoreSubject({
    required this.id,
    required this.name,
    required this.credit,
    this.courseCode,
    this.score,
    this.grade,
    this.rank,
    this.totalStudents,
    this.average,
    this.midterm,
    this.finalExam,
    this.homework,
    this.attendance,
    this.other,
    this.teacher,
    this.semester,
    this.type,
    this.department,
  });

  factory ScoreSubject.fromJson(Map<String, dynamic> json) {
    final chineseName = json['chineseco']?.toString().trim() ?? '';
    final englishName = json['englishco']?.toString().trim() ?? '';
    final rawName = json['name']?.toString().trim() ?? '';
    final resolvedName = rawName.isNotEmpty
        ? rawName
        : (chineseName.isNotEmpty ? chineseName : englishName);
    final sm = json['sm']?.toString().trim();
    final csk = json['csk']?.toString().trim();
    final statecod = json['statecod']?.toString().trim();
    final rawGrade = json['grade']?.toString().trim();
    final isPendingState = statecod != null && statecod.contains('未');
    final parsedScore = isPendingState ? null : _parseDouble(json['score']);
    return ScoreSubject(
      id: json['id']?.toString() ??
          json['courseCode']?.toString() ??
          json['cono']?.toString() ??
          json['seqno']?.toString() ??
          '',
      name: resolvedName,
      credit: _parseDouble(json['credit']) ?? 0.0,
      courseCode: json['courseCode']?.toString() ?? json['cono']?.toString(),
      score: parsedScore,
      grade: (rawGrade != null && rawGrade.isNotEmpty)
          ? rawGrade
          : (statecod != null && statecod.isNotEmpty ? statecod : null),
      rank: _parseInt(json['rank']),
      totalStudents: _parseInt(json['totalStudents']),
      average: _parseDouble(json['average']),
      midterm: _parseDouble(json['midterm']),
      finalExam: _parseDouble(json['finalExam']),
      homework: _parseDouble(json['homework']),
      attendance: _parseDouble(json['attendance']),
      other: _parseDouble(json['other']),
      teacher: json['teacher']?.toString() ??
          json['teacherName']?.toString() ??
          json['teafnam']?.toString(),
      semester: json['semester']?.toString(),
      type: json['type']?.toString() ??
          ((sm != null && sm.isNotEmpty) ? sm : json['esm']?.toString()),
      department: json['department']?.toString() ??
          json['deptnam']?.toString() ??
          ((csk != null && csk.isNotEmpty) ? csk : json['ecsk']?.toString()),
    );
  }

  final String id;
  final String name;
  final double credit;
  final String? courseCode;
  final double? score;
  final String? grade;
  final int? rank;
  final int? totalStudents;
  final double? average;
  final double? midterm;
  final double? finalExam;
  final double? homework;
  final double? attendance;
  final double? other;
  final String? teacher;
  final String? semester;
  final String? type;
  final String? department;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'credit': credit,
      'courseCode': courseCode,
      'score': score,
      'grade': grade,
      'rank': rank,
      'totalStudents': totalStudents,
      'average': average,
      'midterm': midterm,
      'finalExam': finalExam,
      'homework': homework,
      'attendance': attendance,
      'other': other,
      'teacher': teacher,
      'semester': semester,
      'type': type,
      'department': department,
    };
  }

  static double? _parseDouble(v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static int? _parseInt(v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

/// ScoreSubject 擴展方法
extension ScoreSubjectExtension on ScoreSubject {
  /// 是否及格 (60分以上)
  bool get isPassed => score != null && score! >= 60;

  /// 等級分數 (用於 GPA 計算)
  double get gradePoint {
    if (score == null) return 0;
    final s = score!;
    if (s >= 90) return 4.3;
    if (s >= 85) return 4.0;
    if (s >= 80) return 3.7;
    if (s >= 77) return 3.3;
    if (s >= 73) return 3.0;
    if (s >= 70) return 2.7;
    if (s >= 67) return 2.3;
    if (s >= 63) return 2.0;
    if (s >= 60) return 1.7;
    return 0;
  }
}

/// 成績回應
class MyScoresResponse {
  const MyScoresResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory MyScoresResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final semester = json['semester']?.toString();
    ScoresData? scoresData;
    if (rawData is Map) {
      scoresData = ScoresData.fromJson(Map<String, dynamic>.from(rawData));
    } else if (rawData is List) {
      // 官方 getMyScoreHistory 回傳 items 為 List<Map>
      final subjects = rawData
          .whereType<Map>()
          .map((e) {
            final map = Map<String, dynamic>.from(e);
            if (semester != null &&
                semester.isNotEmpty &&
                (map['semester'] == null || map['semester'].toString().isEmpty)) {
              map['semester'] = semester;
            }
            return ScoreSubject.fromJson(map);
          })
          .toList();
      scoresData = ScoresData(
        subjects: subjects,
        currentSemester: semester,
      );
    }
    return MyScoresResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: scoresData,
    );
  }

  final bool success;
  final String message;
  final ScoresData? data;

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

/// 成績資料
/// 使用自定義 fromJson 避免 freezed 產生器問題
class ScoresData {
  const ScoresData({
    this.subjects = const [],
    this.semesters = const [],
    this.currentSemester,
    this.gpa,
    this.totalCredits,
    this.earnedCredits,
    this.rank,
    this.totalStudents,
    this.gpaTrend = const [],
  });

  factory ScoresData.fromJson(Map<String, dynamic> json) {
    final subjects = <ScoreSubject>[];
    if (json['subjects'] is List) {
      for (final item in json['subjects']) {
        if (item is Map<String, dynamic>) {
          subjects.add(ScoreSubject.fromJson(item));
        }
      }
    }
    final semesters = <SemesterInfo>[];
    if (json['semesters'] is List) {
      for (final item in json['semesters']) {
        if (item is Map<String, dynamic>) {
          semesters.add(SemesterInfo.fromJson(item));
        }
      }
    }
    return ScoresData(
      subjects: subjects,
      semesters: semesters,
      currentSemester: json['currentSemester']?.toString(),
      gpa: (json['gpa'] as num?)?.toDouble(),
      totalCredits: (json['totalCredits'] as num?)?.toDouble(),
      earnedCredits: (json['earnedCredits'] as num?)?.toDouble(),
      rank: (json['rank'] as num?)?.toInt(),
      totalStudents: (json['totalStudents'] as num?)?.toInt(),
      gpaTrend: [],
    );
  }

  final List<ScoreSubject> subjects;
  final List<SemesterInfo> semesters;
  final String? currentSemester;
  final double? gpa;
  final double? totalCredits;
  final double? earnedCredits;
  final int? rank;
  final int? totalStudents;
  final List<GPATrendPoint> gpaTrend;

  Map<String, dynamic> toJson() {
    return {
      'subjects': subjects.map((e) => e.toJson()).toList(),
      'semesters': semesters.map((e) => {'id': e.id, 'name': e.name, 'isCurrent': e.isCurrent}).toList(),
      'currentSemester': currentSemester,
      'gpa': gpa,
      'totalCredits': totalCredits,
      'earnedCredits': earnedCredits,
      'rank': rank,
      'totalStudents': totalStudents,
      'gpaTrend': gpaTrend.map((e) => e.toJson()).toList(),
    };
  }
}

/// ScoresData 擴展方法
extension ScoresDataExtension on ScoresData {
  /// 本學期 GPA
  double get semesterGpa {
    final semSubjects = subjects.where((s) => s.semester == currentSemester).toList();
    if (semSubjects.isEmpty) return 0;
    double totalPoints = 0;
    double totalCredits = 0;
    for (final s in semSubjects) {
      if (s.score != null) {
        totalPoints += s.gradePoint * s.credit;
        totalCredits += s.credit;
      }
    }
    return totalCredits > 0 ? totalPoints / totalCredits : 0;
  }

  /// 累積 GPA
  double get cumulativeGpa {
    final passedSubjects = subjects.where((s) => s.score != null).toList();
    if (passedSubjects.isEmpty) return 0;
    double totalPoints = 0;
    double totalCredits = 0;
    for (final s in passedSubjects) {
      totalPoints += s.gradePoint * s.credit;
      totalCredits += s.credit;
    }
    return totalCredits > 0 ? totalPoints / totalCredits : 0;
  }
}

/// 課程大綱項目
class CourseOutline {
  const CourseOutline({
    this.pid,
    this.year,
    this.sem,
    this.seqno,
    this.refurl,
    this.officehour,
    this.syllabn,
    this.eSyllabn,
    this.purpos,
    this.ePurpos,
    this.method,
    this.eMethod,
    this.asses,
    this.eAsses,
    this.seqnir,
    this.eSeqnir,
  });

  factory CourseOutline.fromJson(Map<String, dynamic> json) {
    return CourseOutline(
      pid: json['pid']?.toString(),
      year: json['year']?.toString(),
      sem: json['sem']?.toString(),
      seqno: json['seqno']?.toString(),
      refurl: json['refurl']?.toString(),
      officehour: json['officehour']?.toString(),
      syllabn: json['syllabn']?.toString(),
      eSyllabn: json['eSyllabn']?.toString(),
      purpos: json['purpos']?.toString(),
      ePurpos: json['ePurpos']?.toString(),
      method: json['method']?.toString(),
      eMethod: json['eMethod']?.toString(),
      asses: json['asses']?.toString(),
      eAsses: json['eAsses']?.toString(),
      seqnir: json['seqnir']?.toString(),
      eSeqnir: json['eSeqnir']?.toString(),
    );
  }

  final String? pid;
  final String? year;
  final String? sem;
  final String? seqno;
  final String? refurl;
  final String? officehour;
  final String? syllabn;
  final String? eSyllabn;
  final String? purpos;
  final String? ePurpos;
  final String? method;
  final String? eMethod;
  final String? asses;
  final String? eAsses;
  final String? seqnir;
  final String? eSeqnir;

  Map<String, dynamic> toJson() {
    return {
      'pid': pid,
      'year': year,
      'sem': sem,
      'seqno': seqno,
      'refurl': refurl,
      'officehour': officehour,
      'syllabn': syllabn,
      'eSyllabn': eSyllabn,
      'purpos': purpos,
      'ePurpos': ePurpos,
      'method': method,
      'eMethod': eMethod,
      'asses': asses,
      'eAsses': eAsses,
      'seqnir': seqnir,
      'eSeqnir': eSeqnir,
    };
  }
}

/// 課程大綱 (包含中英雙語版本)
class CourseDetail {
  const CourseDetail({
    this.outlines = const [],
    this.textbook,
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json) {
    final outlines = <CourseOutline>[];
    if (json['outline'] is List) {
      for (final item in json['outline']) {
        if (item is Map<String, dynamic>) {
          outlines.add(CourseOutline.fromJson(item));
        }
      }
    }
    return CourseDetail(
      outlines: outlines,
      textbook: json['textbook']?.toString(),
    );
  }

  final List<CourseOutline> outlines;
  final String? textbook;

  Map<String, dynamic> toJson() {
    return {
      'outlines': outlines.map((e) => e.toJson()).toList(),
      'textbook': textbook,
    };
  }
}

/// 成績趨勢資料點 (用於圖表)
class GPATrendPoint {
  const GPATrendPoint({
    required this.semester,
    required this.gpa,
    required this.credits,
    required this.subjectCount,
  });

  factory GPATrendPoint.fromJson(Map<String, dynamic> json) {
    return GPATrendPoint(
      semester: json['semester']?.toString() ?? '',
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
      credits: (json['credits'] as num?)?.toDouble() ?? 0.0,
      subjectCount: (json['subjectCount'] as num?)?.toInt() ?? 0,
    );
  }

  final String semester;
  final double gpa;
  final double credits;
  final int subjectCount;

  Map<String, dynamic> toJson() {
    return {
      'semester': semester,
      'gpa': gpa,
      'credits': credits,
      'subjectCount': subjectCount,
    };
  }
}

/// 課務狀態 (Riverpod 管理)
class CourseState {
  const CourseState({
    this.courses = const [],
    this.scheduleData,
    this.scoresData,
    this.selectedSemester,
    this.isLoadingSchedule = false,
    this.isLoadingScores = false,
    this.error,
  });

  factory CourseState.initial() => const CourseState();

  final List<Course> courses;
  final ScheduleData? scheduleData;
  final ScoresData? scoresData;
  final String? selectedSemester;
  final bool isLoadingSchedule;
  final bool isLoadingScores;
  final String? error;

  CourseState copyWith({
    List<Course>? courses,
    ScheduleData? scheduleData,
    ScoresData? scoresData,
    String? selectedSemester,
    bool? isLoadingSchedule,
    bool? isLoadingScores,
    String? error,
  }) {
    return CourseState(
      courses: courses ?? this.courses,
      scheduleData: scheduleData ?? this.scheduleData,
      scoresData: scoresData ?? this.scoresData,
      selectedSemester: selectedSemester ?? this.selectedSemester,
      isLoadingSchedule: isLoadingSchedule ?? this.isLoadingSchedule,
      isLoadingScores: isLoadingScores ?? this.isLoadingScores,
      error: error ?? this.error,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courses': courses.map((e) => e.toJson()).toList(),
      'scheduleData': scheduleData?.toJson(),
      'scoresData': scoresData?.toJson(),
      'selectedSemester': selectedSemester,
      'isLoadingSchedule': isLoadingSchedule,
      'isLoadingScores': isLoadingScores,
      'error': error,
    };
  }
}