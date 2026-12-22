// IRS 持續連線工作階段管理器（跨分頁保持 MQTT 連線）
// - 切換分頁時不斷開連線，直到關閉 App、登出、手動斷開或下課後 5 分鐘自動斷開
// - 只要處於連線狀態，收到新題目時即使該課程未加入背景監控清單，也立即發送本地推播通知

import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/services/irs_mqtt_service.dart';
import '../../../core/services/notification_service.dart';
import '../models/irs_models.dart';

class IrsLiveSessionManager {
  IrsLiveSessionManager._();
  static final IrsLiveSessionManager instance = IrsLiveSessionManager._();

  IrsMqttService? _mqttService;
  Timer? _autoDisconnectTimer;

  // 跨分頁保留的連線與作答狀態
  String? selectedClassId;
  String? selectedTeacherNo;
  String selectedClassName = '';
  String selectedTeacherName = '';
  String? classEndTime;
  DateTime? scheduledDisconnectAt;

  List<IrsStudentClass> classes = <IrsStudentClass>[];
  List<IrsRealtimeTeacher> teachers = <IrsRealtimeTeacher>[];

  bool isConnected = false;
  bool isSubscribed = false;
  int phoneTimeDiffSeconds = 0;
  String secno = '';
  String? currentSeqno;
  bool canAskTeacher = false;

  String ansUserId = '';
  bool isStudentRole = true;

  IrsRealtimeQuestion? currentQuestion;
  String? activeQuid;
  DateTime? questionDeadline;
  int totalPeriod = 0;
  bool hasAnswered = false;

  String? _lastNotifiedQuid;
  bool _isManualDisconnect = false;

  static const MethodChannel _irsMonitorChannel =
      MethodChannel('com.potatossever.ikmuplus/irs_monitor');

  Future<void> _syncManualIrsSessionToNative({
    required bool active,
    String courseName = '',
  }) async {
    if (kIsWeb) return;
    try {
      await _irsMonitorChannel.invokeMethod<void>(
        'setManualIrsSession',
        <String, dynamic>{
          'active': active,
          'courseName': courseName,
          'classId': selectedClassId ?? '',
          'teacherNo': selectedTeacherNo ?? '',
          'disconnectAtMillis': scheduledDisconnectAt?.millisecondsSinceEpoch ?? 0,
        },
      );
    } catch (_) {}
  }

  // 目前掛載中的 IRS 頁面回呼（切換分頁後為 null，但 MQTT 仍持續收訊息）
  void Function(IrsMqttMessage message)? _uiOnMessage;
  void Function(bool connected)? _uiOnConnectionChanged;
  void Function(String error)? _uiOnError;
  IrsHttpMqttSender? _httpSender;

  bool get hasActiveSession =>
      (isConnected || isSubscribed) &&
      (selectedClassId?.isNotEmpty ?? false) &&
      (selectedTeacherNo?.isNotEmpty ?? false);

  /// 掛載前景 UI 回呼（進入 IRS 分頁時呼叫）
  void attachUi({
    required void Function(IrsMqttMessage message) onMessage,
    required void Function(bool connected) onConnectionChanged,
    required void Function(String error) onError,
    required IrsHttpMqttSender httpSender,
  }) {
    _uiOnMessage = onMessage;
    _uiOnConnectionChanged = onConnectionChanged;
    _uiOnError = onError;
    _httpSender = httpSender;
  }

  /// 卸載前景 UI 回呼（離開 IRS 分頁時呼叫，**不會**斷開 MQTT 連線）
  void detachUi() {
    _uiOnMessage = null;
    _uiOnConnectionChanged = null;
    _uiOnError = null;
  }

  /// 取得或建立持久化的 IrsMqttService 實例
  IrsMqttService ensureMqttService({required IrsHttpMqttSender httpSender}) {
    _httpSender = httpSender;
    _mqttService ??= IrsMqttService(
      onMessageReceived: _handleMqttMessage,
      onConnectionChanged: _handleConnectionChanged,
      onError: _handleError,
      httpSender: ({
        required String topic,
        required String msg,
        required String quid,
        String? msgType,
      }) async {
        final sender = _httpSender;
        if (sender == null) return false;
        return sender(topic: topic, msg: msg, quid: quid, msgType: msgType);
      },
    );
    return _mqttService!;
  }

  /// 記錄當前連線資訊並排程「下課後 5 分鐘」自動斷線
  void updateConnectionContext({
    required String? classId,
    required String? teacherNo,
    required String className,
    required String teacherName,
    required String? endTime,
    required String ansUserId,
    required bool isStudentRole,
    String? seqno,
  }) {
    selectedClassId = classId;
    selectedTeacherNo = teacherNo;
    selectedClassName = className;
    selectedTeacherName = teacherName;
    classEndTime = endTime;
    this.ansUserId = ansUserId;
    this.isStudentRole = isStudentRole;
    if (seqno != null && seqno.isNotEmpty) {
      currentSeqno = seqno;
    }
    _scheduleAutoDisconnect(endTime);
    if (isConnected) {
      unawaited(
        _syncManualIrsSessionToNative(
          active: true,
          courseName: className.isNotEmpty ? className : (classId ?? 'IRS'),
        ),
      );
    }
  }

  /// 排程下課後 5 分鐘自動斷開連線
  void _scheduleAutoDisconnect(String? endTimeStr) {
    _autoDisconnectTimer?.cancel();
    _autoDisconnectTimer = null;
    scheduledDisconnectAt = null;

    if (endTimeStr == null || endTimeStr.trim().isEmpty) return;
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(endTimeStr.trim());
    if (match == null) return;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return;

    final now = DateTime.now();
    final classEnd = DateTime(now.year, now.month, now.day, hour, minute);
    final disconnectAt = classEnd.add(const Duration(minutes: 5));

    if (!disconnectAt.isAfter(now)) {
      // 若使用者在下課超過 5 分鐘後仍手動連線，不立刻踢斷，留到關閉 App 或手動斷開
      return;
    }

    scheduledDisconnectAt = disconnectAt;
    final delay = disconnectAt.difference(now);
    debugPrint(
      '[IRS_LIVE] 已排程於下課後 5 分鐘 (${disconnectAt.hour.toString().padLeft(2, '0')}:${disconnectAt.minute.toString().padLeft(2, '0')}) 自動斷開連線',
    );
    _autoDisconnectTimer = Timer(delay, () {
      debugPrint('[IRS_LIVE] 已達下課後 5 分鐘，自動斷開 IRS 連線');
      unawaited(disconnectAndClear());
    });
  }

  /// 僅取消訂閱目前主題（切換課程或老師時使用）
  Future<void> unsubscribeOnly() async {
    _isManualDisconnect = true;
    _autoDisconnectTimer?.cancel();
    _autoDisconnectTimer = null;
    scheduledDisconnectAt = null;
    await _mqttService?.unsubscribe();
    isSubscribed = false;
  }

  /// 完整斷開連線並清空工作階段（登出、下課後 5 分鐘自動斷線、手動斷線時呼叫）
  Future<void> disconnectAndClear() async {
    _isManualDisconnect = true;
    _autoDisconnectTimer?.cancel();
    _autoDisconnectTimer = null;
    scheduledDisconnectAt = null;

    try {
      await _mqttService?.unsubscribe().timeout(
            const Duration(seconds: 2),
            onTimeout: () {},
          );
    } catch (_) {}
    _mqttService?.dispose();
    _mqttService = null;

    isConnected = false;
    isSubscribed = false;
    unawaited(_syncManualIrsSessionToNative(active: false));
    currentQuestion = null;
    activeQuid = null;
    questionDeadline = null;
    totalPeriod = 0;
    hasAnswered = false;
    _lastNotifiedQuid = null;

    _uiOnConnectionChanged?.call(false);
  }

  /// 更新目前進行中的題目狀態（供 UI 同步或背景接收時記錄）
  void recordActiveQuestion({
    required IrsRealtimeQuestion question,
    required int remainingSeconds,
    required int totalSeconds,
    required bool answered,
  }) {
    currentQuestion = question;
    activeQuid = question.id;
    totalPeriod = totalSeconds;
    hasAnswered = answered;
    questionDeadline = remainingSeconds > 0
        ? DateTime.now().add(Duration(seconds: remainingSeconds))
        : null;
  }

  /// 清除目前題目（題目結束或切換課程時呼叫）
  void clearActiveQuestion() {
    currentQuestion = null;
    activeQuid = null;
    questionDeadline = null;
    totalPeriod = 0;
    hasAnswered = false;
  }

  /// 取得題目剩餘倒數秒數
  int get remainingQuestionSeconds {
    final deadline = questionDeadline;
    if (deadline == null) return 0;
    final left = deadline.difference(DateTime.now()).inSeconds;
    return left > 0 ? left : 0;
  }

  /// 針對收到的新題目發送本地通知（不限是否在背景監控清單內，同題目去重）
  Future<void> notifyQuestionIfNew(IrsRealtimeQuestion question) async {
    final quid = question.id.trim();
    if (quid.isEmpty || quid == _lastNotifiedQuid) return;
    final classId = selectedClassId ?? '';
    final teacherNo = selectedTeacherNo ?? '';
    if (classId.isEmpty || teacherNo.isEmpty) return;

    _lastNotifiedQuid = quid;
    final preview = question.content.trim();
    await NotificationService.instance.showIrsQuestionNotification(
      target: IrsNotificationTarget(
        classId: classId,
        teacherNo: teacherNo,
        className: selectedClassName,
        teacherName: selectedTeacherName,
        seqno: currentSeqno,
        quid: quid,
      ),
      questionPreview: preview,
    );
  }

  void _handleConnectionChanged(bool connected) {
    final wasConnected = isConnected;
    isConnected = connected;
    if (connected) {
      _isManualDisconnect = false;
      unawaited(
        NotificationService.instance.cancelIrsConnectionAlertNotification(),
      );
      if ((selectedClassId?.isNotEmpty ?? false) &&
          (selectedTeacherNo?.isNotEmpty ?? false)) {
        isSubscribed = true;
      }
      unawaited(
        _syncManualIrsSessionToNative(
          active: true,
          courseName: selectedClassName.isNotEmpty
              ? selectedClassName
              : (selectedClassId ?? 'IRS'),
        ),
      );
    } else {
      isSubscribed = false;
      unawaited(_syncManualIrsSessionToNative(active: false));
      if (wasConnected && !_isManualDisconnect) {
        final courseLabel = selectedClassName.isNotEmpty
            ? selectedClassName
            : (selectedClassId ?? 'IRS');
        unawaited(
          NotificationService.instance.showIrsConnectionAlertNotification(
            title: 'IRS 連線中斷警告',
            body: '「$courseLabel」的 IRS 即時連線已中斷，請檢查網路或重新連線以免漏接題目。',
          ),
        );
      }
    }
    _uiOnConnectionChanged?.call(connected);
  }

  void _handleError(String error) {
    if (!_isManualDisconnect && error.trim().isNotEmpty) {
      final courseLabel = selectedClassName.isNotEmpty
          ? selectedClassName
          : (selectedClassId ?? 'IRS');
      unawaited(
        NotificationService.instance.showIrsConnectionAlertNotification(
          title: 'IRS 連線異常警告',
          body: '「$courseLabel」連線發生問題：${error.trim()}',
        ),
      );
    }
    _uiOnError?.call(error);
  }

  void _handleMqttMessage(IrsMqttMessage message) {
    // 收到新題目時：無論目前是否停留在 IRS 分頁、也無論課程是否在監控清單中，皆檢查並推播通知
    if ((message.msgType == IrsMqttMsgType.quickQuiz ||
            message.msgType == IrsMqttMsgType.examPaper) &&
        message.question != null) {
      unawaited(_handleIncomingQuestionInSession(message.question!));
    }
    // 若 IRS 頁面目前在前景，同步轉交給 UI 即時渲染
    _uiOnMessage?.call(message);
  }

  Future<void> _handleIncomingQuestionInSession(Map<String, dynamic> q) async {
    final question = IrsRealtimeQuestion.fromJson(q);
    final questionId = question.id;
    if (questionId.isEmpty) return;

    // 1. seqList 過濾（僅學生）
    final seqList = question.seqList ?? '';
    if (isStudentRole &&
        currentSeqno != null &&
        currentSeqno!.isNotEmpty &&
        seqList.isNotEmpty &&
        !seqList.contains(currentSeqno!)) {
      return;
    }

    // 2. assignStuList 過濾
    final assignStuList = q['assignStuList'];
    if (assignStuList is List && assignStuList.isNotEmpty) {
      final isAssigned = assignStuList.any((item) {
        if (item is Map) {
          final stuNo = item['stuNo']?.toString() ?? '';
          return ansUserId.isNotEmpty && stuNo.contains(ansUserId);
        }
        return false;
      });
      if (!isAssigned) return;
    }

    // 3. 檢查是否已逾時
    int periodSeconds = question.period;
    final endTime = _parseServerDateTime(question.answerTime);
    if (endTime != null) {
      final diffSeconds =
          endTime.difference(DateTime.now()).inSeconds - phoneTimeDiffSeconds;
      if (diffSeconds < 0) return;
      if (periodSeconds <= 0 || diffSeconds < periodSeconds) {
        periodSeconds = diffSeconds;
      }
    }

    // 4. 檢查是否已作答過
    try {
      if (ansUserId.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final already = prefs.getString('${ansUserId}_$questionId') ?? '';
        if (already.isNotEmpty) return;
      }
    } catch (_) {}

    // 5. 記錄最新進行中題目（讓切回 IRS 分頁時能立即顯示與接續倒數）
    recordActiveQuestion(
      question: question,
      remainingSeconds: periodSeconds,
      totalSeconds: question.period > 0 ? question.period : periodSeconds,
      answered: false,
    );

    // 6. 發送新題目本地通知（即使不在背景監控清單內也跳通知）
    await notifyQuestionIfNew(question);
  }

  DateTime? _parseServerDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final s = raw.trim();
    final full = RegExp(
      r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?$',
    ).firstMatch(s);
    if (full != null) {
      return DateTime(
        int.parse(full.group(1)!),
        int.parse(full.group(2)!),
        int.parse(full.group(3)!),
        int.parse(full.group(4)!),
        int.parse(full.group(5)!),
        full.group(6) != null ? int.parse(full.group(6)!) : 0,
      );
    }
    return DateTime.tryParse(s.replaceAll('/', '-'));
  }
}
