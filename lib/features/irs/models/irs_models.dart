// ignore_for_file: invalid_annotation_target

// IRS 答題系統模型
// 對應 KMU IRS 系統 API 與原生 Android (IRSActivity / IRSRecordActivity)

import 'dart:convert';

import 'dart:ui' show Locale;
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/api/models/course_models.dart'
    show formatLocalizedPersonName;

part 'irs_models.freezed.dart';
part 'irs_models.g.dart';

// ===========================================
// 工具函數：對齊 Java JSONObject.getString() 行為
// 將任何型別 (int, bool, String, null) 安全轉為 String
// ===========================================
String? _asString(Object? value) {
  if (value == null) return null;
  return value.toString().trim();
}

int _asInt(Object? value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim()) ?? fallback;
}

bool _asBool(Object? value, [bool fallback = false]) {
  if (value == null) return fallback;
  if (value is bool) return value;
  final s = value.toString().trim().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return fallback;
}

List<IrsSubOption>? _parseSubOptionList(Object? raw) {
  if (raw == null) return null;
  Object? decoded = raw;
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') return null;
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return null;
    }
  }
  if (decoded is List) {
    return decoded
        .whereType<Map>()
        .map((e) => IrsSubOption.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
  return null;
}

/// 自訂 JSON key 解析器：將任意值安全轉 String (nullable)
String? _parseStringKey(Object? value) => _asString(value);

/// 自訂 JSON key 解析器：將任意值安全轉 String (非 nullable，空字串作為預設)
String _parseStringKeyOrEmpty(Object? value) => _asString(value) ?? '';

/// 自訂 JSON key 解析器：將任意值安全轉 int
int _parseIntKey(Object? value) => _asInt(value);

/// 自訂 JSON key 解析器：將任意值安全轉 int?
int? _parseNullableIntKey(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

/// 自訂 JSON key 解析器：將任意值安全轉 bool?
bool? _parseBoolKey(Object? value) => _asBool(value);

/// 自訂 JSON key 解析器：將任意值安全轉 bool (非 nullable)
bool _parseBoolKeyOrFalse(Object? value) => _asBool(value);

List<IrsRealtimeOption> _parseRealtimeOptionList(Object? raw) {
  if (raw == null) return const <IrsRealtimeOption>[];
  Object? decoded = raw;
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') return const <IrsRealtimeOption>[];
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return const <IrsRealtimeOption>[];
    }
  }
  if (decoded is List) {
    return decoded
        .whereType<Map>()
        .map((e) => IrsRealtimeOption.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
  return const <IrsRealtimeOption>[];
}

List<IrsRealtimeSubQuestion> _parseRealtimeSubQuestionList(Object? raw) {
  if (raw == null) return const <IrsRealtimeSubQuestion>[];
  Object? decoded = raw;
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') {
      return const <IrsRealtimeSubQuestion>[];
    }
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return const <IrsRealtimeSubQuestion>[];
    }
  }
  if (decoded is List) {
    return decoded
        .whereType<Map>()
        .map(
          (e) => IrsRealtimeSubQuestion.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }
  return const <IrsRealtimeSubQuestion>[];
}

List<IrsRealtimeTeacher> _parseRealtimeTeacherList(Object? raw) {
  if (raw == null) return const <IrsRealtimeTeacher>[];
  Object? decoded = raw;
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') {
      return const <IrsRealtimeTeacher>[];
    }
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return const <IrsRealtimeTeacher>[];
    }
  }
  if (decoded is List) {
    return decoded
        .whereType<Map>()
        .map((e) => IrsRealtimeTeacher.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
  return const <IrsRealtimeTeacher>[];
}

List<IrsSubQuestion> _parseSubQuestionList(Object? raw) {
  if (raw == null) return const <IrsSubQuestion>[];
  Object? decoded = raw;
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') return const <IrsSubQuestion>[];
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return const <IrsSubQuestion>[];
    }
  }
  if (decoded is List) {
    return decoded
        .whereType<Map>()
        .map((e) => IrsSubQuestion.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
  return const <IrsSubQuestion>[];
}

// ===========================================
// readValue 別名讀取器 (對齊官方 APK 各 API 回應鍵名)
// ===========================================
Object? _readClassId(Map json, String key) => json['classId'] ?? json['cono'];

Object? _readClassName(Map json, String key) =>
    json['className'] ?? json['chineseco'] ?? json['englishco'];

Object? _readTeacherId(Map json, String key) =>
    json['teacherNo'] ?? json['teafno'] ?? json['teacherno'];

Object? _readTeacherName(Map json, String key) =>
    json['teacherName'] ?? json['teafnam'] ?? json['teafenam'];

Object? _readRealtimeQuestionId(Map json, String key) =>
    json['questionId'] ?? json['quid'] ?? json['qseq'];

Object? _readRealtimeContent(Map json, String key) =>
    json['description'] ?? json['content'] ?? json['ques'];

Object? _readRealtimeOptions(Map json, String key) =>
    json['optionList'] ?? json['options'];

Object? _readRealtimeSubQuestions(Map json, String key) =>
    json['subQuList'] ?? json['subquList'] ?? json['subQuestions'];

Object? _readRealtimeAnswerTime(Map json, String key) =>
    json['endTime'] ?? json['answerTime'];

Object? _readRealtimeImagePath(Map json, String key) =>
    json['imgPath'] ?? json['imagePath'];

/// IRS 問卷/答題活動
@freezed
abstract class IrsQuestionnaire with _$IrsQuestionnaire {
  const factory IrsQuestionnaire({
    required String id,
    required String title,
    required String description,
    required String startTime,
    required String endTime,
    required bool isActive,
    required int questionCount,
    String? category,
    String? targetAudience,
    @Default(false) bool isSubmitted,
  }) = _IrsQuestionnaire;

  factory IrsQuestionnaire.fromJson(Map<String, dynamic> json) =>
      _$IrsQuestionnaireFromJson(json);
}

/// IRS 題目
@freezed
abstract class IrsQuestion with _$IrsQuestion {
  const factory IrsQuestion({
    required String id,
    required String questionnaireId,
    required int sequence,
    required String content,
    required IrsQuestionType type,
    required List<IrsOption> options,
    required bool isRequired,
    String? description,
    int? maxSelections,
  }) = _IrsQuestion;

  factory IrsQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsQuestionFromJson(json);
}

/// IRS 題目類型
enum IrsQuestionType {
  @JsonValue('single')
  singleChoice,
  @JsonValue('multiple')
  multipleChoice,
  @JsonValue('text')
  textInput,
  @JsonValue('scale')
  scale,
}

/// IRS 選項
@freezed
abstract class IrsOption with _$IrsOption {
  const factory IrsOption({
    required String id,
    required String content,
    int? score,
  }) = _IrsOption;

  factory IrsOption.fromJson(Map<String, dynamic> json) =>
      _$IrsOptionFromJson(json);
}

/// IRS 答題提交請求
@freezed
abstract class IrsSubmissionRequest with _$IrsSubmissionRequest {
  const factory IrsSubmissionRequest({
    required String questionnaireId,
    required List<IrsAnswer> answers,
    String? userId,
  }) = _IrsSubmissionRequest;

  factory IrsSubmissionRequest.fromJson(Map<String, dynamic> json) =>
      _$IrsSubmissionRequestFromJson(json);
}

/// IRS 答案
@freezed
abstract class IrsAnswer with _$IrsAnswer {
  const factory IrsAnswer({
    required String questionId,
    required List<String> optionIds,
    String? textAnswer,
  }) = _IrsAnswer;

  factory IrsAnswer.fromJson(Map<String, dynamic> json) =>
      _$IrsAnswerFromJson(json);
}

/// IRS 提交回應
@freezed
abstract class IrsSubmissionResponse with _$IrsSubmissionResponse {
  const factory IrsSubmissionResponse({
    required bool success,
    required String message,
    String? submissionId,
    @Default(0) int score,
  }) = _IrsSubmissionResponse;

  factory IrsSubmissionResponse.fromJson(Map<String, dynamic> json) =>
      _$IrsSubmissionResponseFromJson(json);
}

/// IRS 問卷詳情 (包含題目)
@freezed
abstract class IrsQuestionnaireDetail with _$IrsQuestionnaireDetail {
  const factory IrsQuestionnaireDetail({
    required IrsQuestionnaire questionnaire,
    required List<IrsQuestion> questions,
  }) = _IrsQuestionnaireDetail;

  factory IrsQuestionnaireDetail.fromJson(Map<String, dynamic> json) =>
      _$IrsQuestionnaireDetailFromJson(json);
}

/// IRS 狀態
@freezed
abstract class IrsState with _$IrsState {
  const factory IrsState({
    @Default([]) List<IrsQuestionnaire> questionnaires,
    IrsQuestionnaireDetail? currentQuestionnaire,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    String? error,
    @Default(0) int currentQuestionIndex,
    @Default({}) Map<String, List<String>> userAnswers,
    @Default({}) Map<String, String> userTextAnswers,
    // 學生歷史記錄
    @Default([]) List<IrsStudentClass> studentClasses,
    @Default([]) List<IrsAnswerRecord> answerRecords,
    @Default([]) List<IrsAnswerRecord> askRecords,
    @Default(0) int historyTab,
    String? selectedCourseId,
    // IRS 即時答題 & 詳情
    @Default([]) List<IrsStudentClass> currentClasses,
    @Default([]) List<IrsRealtimeTeacher> availableTeachers,
    IrsExamDetail? examDetail,
    @Default(false) bool isLoadingHistory,
    @Default(false) bool isLoadingExamDetail,
    String? historyError,
  }) = _IrsState;

  factory IrsState.initial() => const IrsState();
}

// ===========================================
// 學生歷史記錄模型 (對齊 IRSRecordActivity.java)
// ===========================================

/// 學生課程 (對齊 irsCurrentClass/{userId} 與 irs/stu/class 回傳)
/// 欄位：classId/cono, className/chineseco, englishco, teafno, teafnam, seqno, teacherList, classRoom
@freezed
abstract class IrsStudentClass with _$IrsStudentClass {
  const IrsStudentClass._();

  const factory IrsStudentClass({
    @JsonKey(name: 'classId', readValue: _readClassId, fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String id,
    @JsonKey(name: 'className', readValue: _readClassName, fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String name,
    @JsonKey(name: 'englishco', fromJson: _parseStringKey) String? englishName,
    @JsonKey(name: 'teafno', fromJson: _parseStringKey) String? teacherNo,
    @JsonKey(name: 'teafnam', fromJson: _parseStringKey) String? teacherName,
    @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
    @JsonKey(name: 'classRoom', fromJson: _parseStringKey) String? classRoom,
    @JsonKey(fromJson: _parseStringKey) String? startTime,
    @JsonKey(fromJson: _parseStringKey) String? endTime,
    @JsonKey(name: 'teacherList', fromJson: _parseRealtimeTeacherList)
    @Default([])
    List<IrsRealtimeTeacher> teacherList,
  }) = _IrsStudentClass;

  factory IrsStudentClass.fromJson(Map<String, dynamic> json) =>
      _$IrsStudentClassFromJson(json);

  String get displayName {
    if (name.isNotEmpty) return name;
    if (englishName != null && englishName!.isNotEmpty) return englishName!;
    return id;
  }

  /// 依目前語系回傳課程名稱（英文語系優先使用 englishco，若為空則回退中文）
  String localizedName(Locale locale) {
    if (locale.languageCode == 'en') {
      final en = englishName?.trim();
      if (en != null && en.isNotEmpty) return en;
    }
    return displayName;
  }

  // 相容舊欄位名
  String? get courseId => id;
  String? get courseName => name;
  String? get courseSeqno => seqno;
}

/// 學生作答/提問記錄
/// 對齊 IRSRecordActivity.java parseList 與 IRSRecordListViewAdapter.java
/// 14 欄位：qseq, ques, ans, correct, hideAns, ansUsrId, ansTime, isMulti, score, scoreType, qType, subquList, optionList, imgPath
/// 關鍵：所有欄位在 Java 端均以 getString() 讀取，故這裡用自訂 parser 統一轉型
@freezed
abstract class IrsAnswerRecord with _$IrsAnswerRecord {
  const IrsAnswerRecord._();

  const factory IrsAnswerRecord({
    @JsonKey(name: 'myScore', fromJson: _parseIntKey) @Default(0) int myScore,
    @JsonKey(name: 'totalScore', fromJson: _parseIntKey) @Default(0) int totalScore,
    @JsonKey(name: 'questionId', fromJson: _parseStringKey) String? questionId,
    @JsonKey(name: 'cono', fromJson: _parseStringKey) String? cono,
    @JsonKey(name: 'courseName', fromJson: _parseStringKey) String? courseName,
    @JsonKey(name: 'questionType', fromJson: _parseStringKey) String? questionType,
    @JsonKey(name: 'description', fromJson: _parseStringKey) String? description,
    @JsonKey(name: 'ansTime', fromJson: _parseStringKey) String? ansTime,
    @JsonKey(name: 'teafNam', fromJson: _parseStringKey) String? teafNam,
    @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) String? teafEnam,
    @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
    @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) String? stdAnswer,
    @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) String? myAnswer,
    @JsonKey(name: 'correct', fromJson: _parseBoolKey) bool? correct,
    @JsonKey(name: 'hideAns', fromJson: _parseBoolKey) bool? hideAns,
    @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) String? scoreDesc,
    @JsonKey(name: 'optionList', fromJson: _parseSubOptionList) List<IrsSubOption>? optionList,
    // 提問記錄 (askList) 欄位
    @JsonKey(name: 'pid', fromJson: _parseStringKey) String? pid,
    @JsonKey(name: 'askTime', fromJson: _parseStringKey) String? askTime,
    @JsonKey(name: 'askDesc', fromJson: _parseStringKey) String? askDesc,
    @JsonKey(name: 'replyContent', fromJson: _parseStringKey) String? replyContent,
    @JsonKey(name: 'replied', fromJson: _parseBoolKey) bool? replied,
  }) = _IrsAnswerRecord;

  factory IrsAnswerRecord.fromJson(Map<String, dynamic> json) =>
      _$IrsAnswerRecordFromJson(json);

  bool get isAskRecord => pid != null && pid!.isNotEmpty;

  bool get isExamPaper => questionType == '99';

  // 相容舊欄位名
  String? get title => description;
  String? get answerTime => ansTime;
  String? get courseId => cono;
  List<Map<String, dynamic>>? get options => optionList?.map((e) => e.toJson()).toList();

  /// 依目前語系回傳授課教師姓名
  String localizedTeacherName(Locale locale) {
    return formatLocalizedPersonName(
      locale: locale,
      zhName: teafNam,
      enName: teafEnam,
    );
  }
}

/// 考試詳情 (對齊 irs/stu/examDetail 回應與 IRSRecordActivity.show99View)
/// 欄位：description, teacherno, teafNam, teafEnam, ansTime, totalScore, myScore, hideAns, subquList
@freezed
abstract class IrsExamDetail with _$IrsExamDetail {
  const IrsExamDetail._();

  const factory IrsExamDetail({
    @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String description,
    @JsonKey(name: 'teacherno', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String teacherno,
    @JsonKey(name: 'teafNam', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String teafNam,
    @JsonKey(name: 'teafEnam', fromJson: _parseStringKey) String? teafEnam,
    @JsonKey(name: 'ansTime', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String ansTime,
    @JsonKey(name: 'totalScore', fromJson: _parseIntKey)
    @Default(0)
    int totalScore,
    @JsonKey(name: 'myScore', fromJson: _parseIntKey) @Default(0) int myScore,
    @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
    @Default(false)
    bool hideAns,
    @JsonKey(name: 'subquList', fromJson: _parseSubQuestionList)
    @Default([])
    List<IrsSubQuestion> subquList,
  }) = _IrsExamDetail;

  factory IrsExamDetail.fromJson(Map<String, dynamic> json) =>
      _$IrsExamDetailFromJson(json);

  // 相容舊欄位名 (供頁面與 Provider 使用)
  String get answerTime => ansTime;
  String get teacherName => teafNam;
  String? get teacherEnglishName => teafEnam;
  String get question => description;
  List<IrsSubQuestion> get subQuestions => subquList;

  /// 依目前語系回傳授課教師姓名
  String localizedTeacherName(Locale locale) {
    return formatLocalizedPersonName(
      locale: locale,
      zhName: teafNam,
      enName: teafEnam,
    );
  }
}

/// 子題目詳情 (對齊 IRSRecordActivity.show99View subquList 元素)
/// 欄位：questionId, questionType (int), description, optionList, imgPath, stdAnswer, myAnswer, score, correct, hideAns, scoreDesc
@freezed
abstract class IrsSubQuestion with _$IrsSubQuestion {
  const IrsSubQuestion._();

  const factory IrsSubQuestion({
    @JsonKey(name: 'questionId', fromJson: _parseStringKey) String? questionId,
    @JsonKey(name: 'questionType', fromJson: _parseIntKey)
    @Default(2)
    int questionType,
    @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String description,
    @JsonKey(name: 'optionList', fromJson: _parseSubOptionList)
    List<IrsSubOption>? optionList,
    @JsonKey(name: 'stdAnswer', fromJson: _parseStringKey) String? stdAnswer,
    @JsonKey(name: 'myAnswer', fromJson: _parseStringKey) String? myAnswer,
    @JsonKey(name: 'score', fromJson: _parseNullableIntKey) int? score,
    @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
    @Default(false)
    bool correct,
    @JsonKey(name: 'hideAns', fromJson: _parseBoolKeyOrFalse)
    @Default(false)
    bool hideAns,
    @JsonKey(name: 'scoreDesc', fromJson: _parseStringKey) String? scoreDesc,
    @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
  }) = _IrsSubQuestion;

  factory IrsSubQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsSubQuestionFromJson(json);
}

/// 子題目/歷史題目選項 (對齊 optionList: optKey, optVal, correct)
@freezed
abstract class IrsSubOption with _$IrsSubOption {
  const IrsSubOption._();

  const factory IrsSubOption({
    @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String optKey,
    @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String optVal,
    @JsonKey(name: 'correct', fromJson: _parseBoolKeyOrFalse)
    @Default(false)
    bool correct,
  }) = _IrsSubOption;

  factory IrsSubOption.fromJson(Map<String, dynamic> json) =>
      _$IrsSubOptionFromJson(json);
}

// ===========================================
// IRS 即時答題模型 (對齊官方 IRSActivity.java parseMsg)
// ===========================================

/// IRS 即時試卷子題 (questionType == "99" 的 subQuList)
@freezed
abstract class IrsRealtimeSubQuestion with _$IrsRealtimeSubQuestion {
  const IrsRealtimeSubQuestion._();

  const factory IrsRealtimeSubQuestion({
    @JsonKey(name: 'subQuOrder', fromJson: _parseIntKey)
    @Default(0)
    int subQuOrder,
    @JsonKey(name: 'questionType', fromJson: _parseStringKeyOrEmpty)
    @Default('2')
    String questionType,
    @JsonKey(name: 'description', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String description,
    @JsonKey(
      name: 'optionList',
      readValue: _readRealtimeOptions,
      fromJson: _parseRealtimeOptionList,
    )
    @Default([])
    List<IrsRealtimeOption> options,
    @JsonKey(name: 'imgPath', fromJson: _parseStringKey) String? imgPath,
    @JsonKey(name: 'imgFile', fromJson: _parseStringKey) String? imgFile,
  }) = _IrsRealtimeSubQuestion;

  factory IrsRealtimeSubQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeSubQuestionFromJson(json);
}

/// IRS 即時題目
/// questionType: "1"=快問快答, "2"=單選, "3"=多選, "4"=文字/填空, "99"=試卷
@freezed
abstract class IrsRealtimeQuestion with _$IrsRealtimeQuestion {
  const IrsRealtimeQuestion._();

  const factory IrsRealtimeQuestion({
    @JsonKey(
      name: 'questionId',
      readValue: _readRealtimeQuestionId,
      fromJson: _parseStringKeyOrEmpty,
    )
    @Default('')
    String id,
    @JsonKey(
      name: 'description',
      readValue: _readRealtimeContent,
      fromJson: _parseStringKeyOrEmpty,
    )
    @Default('')
    String content,
    @JsonKey(name: 'questionType', fromJson: _parseIntKey)
    @Default(2)
    int type,
    @JsonKey(
      name: 'optionList',
      readValue: _readRealtimeOptions,
      fromJson: _parseRealtimeOptionList,
    )
    @Default([])
    List<IrsRealtimeOption> options,
    @JsonKey(name: 'secno', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String secno,
    @JsonKey(
      name: 'endTime',
      readValue: _readRealtimeAnswerTime,
      fromJson: _parseStringKeyOrEmpty,
    )
    @Default('')
    String answerTime,
    @JsonKey(
      name: 'imgPath',
      readValue: _readRealtimeImagePath,
      fromJson: _parseStringKey,
    )
    String? imagePath,
    @JsonKey(name: 'imgFile', fromJson: _parseStringKey) String? imgFile,
    @JsonKey(
      name: 'subQuList',
      readValue: _readRealtimeSubQuestions,
      fromJson: _parseRealtimeSubQuestionList,
    )
    @Default([])
    List<IrsRealtimeSubQuestion> subQuestions,
    @JsonKey(name: 'seqList', fromJson: _parseStringKey) String? seqList,
    @JsonKey(name: 'period', fromJson: _parseIntKey) @Default(0) int period,
  }) = _IrsRealtimeQuestion;

  factory IrsRealtimeQuestion.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeQuestionFromJson(json);

  // 相容舊欄位名
  List<IrsRealtimeSubQuestion> get subQuList => subQuestions;
}

/// IRS 即時選項
@freezed
abstract class IrsRealtimeOption with _$IrsRealtimeOption {
  const IrsRealtimeOption._();

  const factory IrsRealtimeOption({
    @JsonKey(name: 'optKey', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String key,
    @JsonKey(name: 'optVal', fromJson: _parseStringKeyOrEmpty)
    @Default('')
    String value,
  }) = _IrsRealtimeOption;

  factory IrsRealtimeOption.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeOptionFromJson(json);
}

/// IRS 即時答題狀態
@freezed
abstract class IrsRealtimeState with _$IrsRealtimeState {
  const factory IrsRealtimeState({
    @Default([]) List<IrsStudentClass> availableClasses,
    @Default([]) List<IrsRealtimeTeacher> availableTeachers,
    IrsStudentClass? selectedClass,
    IrsRealtimeTeacher? selectedTeacher,
    IrsRealtimeQuestion? currentQuestion,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    String? error,
  }) = _IrsRealtimeState;

  factory IrsRealtimeState.initial() => const IrsRealtimeState();
}

/// IRS 老師資訊 (對齊官方 MyKMUActivity.java:679 teacherList 元素：teacherNo, teacherName, teafenam, seqno)
@freezed
abstract class IrsRealtimeTeacher with _$IrsRealtimeTeacher {
  const IrsRealtimeTeacher._();

  const factory IrsRealtimeTeacher({
    @JsonKey(
      name: 'teacherNo',
      readValue: _readTeacherId,
      fromJson: _parseStringKeyOrEmpty,
    )
    @Default('')
    String id,
    @JsonKey(
      name: 'teacherName',
      readValue: _readTeacherName,
      fromJson: _parseStringKeyOrEmpty,
    )
    @Default('')
    String name,
    @JsonKey(name: 'teafenam', fromJson: _parseStringKey) String? englishName,
    @JsonKey(name: 'seqno', fromJson: _parseStringKey) String? seqno,
  }) = _IrsRealtimeTeacher;

  factory IrsRealtimeTeacher.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeTeacherFromJson(json);

  // 相容舊欄位名
  String get teacherNo => id;
  String get teacherName => name;

  /// 依目前語系回傳教師姓名（自動拆分中英合併字串，英文只顯示英文、中文只顯示中文）
  String localizedName(Locale locale) {
    final formatted = formatLocalizedPersonName(
      locale: locale,
      zhName: name,
      enName: englishName,
    );
    return formatted.isNotEmpty ? formatted : id;
  }
}

/// IRS 即時答題提交請求
@freezed
abstract class IrsRealtimeSubmitRequest with _$IrsRealtimeSubmitRequest {
  const factory IrsRealtimeSubmitRequest({
    required String classId,
    required String studentId,
    required String teacherNo,
    required String secno,
    required String username,
    required List<IrsRealtimeAnswer> answers,
  }) = _IrsRealtimeSubmitRequest;

  factory IrsRealtimeSubmitRequest.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeSubmitRequestFromJson(json);
}

/// IRS 即時答題答案
@freezed
abstract class IrsRealtimeAnswer with _$IrsRealtimeAnswer {
  const factory IrsRealtimeAnswer({
    required String questionId,
    required List<String> optionIds,
    String? textAnswer,
  }) = _IrsRealtimeAnswer;

  factory IrsRealtimeAnswer.fromJson(Map<String, dynamic> json) =>
      _$IrsRealtimeAnswerFromJson(json);
}