import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../../auth/review_demo_account.dart';
import '../../config/app_environment.dart';
import '../../utils/logger.dart';

/// 透過後端 HTTP API (URL_IRS_MQTTSEND) 轉發 MQTT 訊息的函式介面
/// 對齊 IRSActivity.java SendData4Type99：topic, message, quid, [msgType]
typedef IrsHttpMqttSender = Future<bool> Function({
  required String topic,
  required String msg,
  required String quid,
  String? msgType,
});

/// IRS MQTT 訊息類型
enum IrsMqttMsgType {
  quickQuiz, // 0 - 接收題目 (快問快答/一般題/試卷)
  answerConfirm, // 1 - 作答送出
  studentAsk, // 2 - 學生發問推播
  teacherReply, // 3 - 學生提問 / 教師回覆
  answerCompleted, // 4 - 作答完成確認 (ansSuccess)
  heartbeat, // 98 - 收到題目回報/心跳
  examPaper, // 99 - 試卷
  unknown,
}

/// IRS MQTT 訊息結構
class IrsMqttMessage {
  const IrsMqttMessage({
    required this.msgType,
    required this.rawPayload,
    this.topic,
    this.question,
    this.userId,
    this.rawJson,
  });

  factory IrsMqttMessage.fromRaw(String payload, {String? topic}) {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) {
        return IrsMqttMessage(
          msgType: IrsMqttMsgType.unknown,
          rawPayload: payload,
          topic: topic,
        );
      }
      final json = Map<String, dynamic>.from(decoded);
      final msgTypeStr = json['msgType']?.toString() ?? '';
      final type = _parseMsgType(msgTypeStr);
      return IrsMqttMessage(
        msgType: type,
        rawPayload: payload,
        topic: topic,
        question: json['question'] is Map
            ? Map<String, dynamic>.from(json['question'] as Map)
            : null,
        userId: json['userId']?.toString(),
        rawJson: json,
      );
    } catch (_) {
      return IrsMqttMessage(
        msgType: IrsMqttMsgType.unknown,
        rawPayload: payload,
        topic: topic,
      );
    }
  }

  final IrsMqttMsgType msgType;
  final String rawPayload;
  final String? topic;
  final Map<String, dynamic>? question;
  final String? userId;
  final Map<String, dynamic>? rawJson;

  static IrsMqttMsgType _parseMsgType(String s) {
    switch (s) {
      case '0':
        return IrsMqttMsgType.quickQuiz;
      case '1':
        return IrsMqttMsgType.answerConfirm;
      case '2':
        return IrsMqttMsgType.studentAsk;
      case '3':
        return IrsMqttMsgType.teacherReply;
      case '4':
        return IrsMqttMsgType.answerCompleted;
      case '98':
        return IrsMqttMsgType.heartbeat;
      case '99':
        return IrsMqttMsgType.examPaper;
      default:
        return IrsMqttMsgType.unknown;
    }
  }
}

class IrsMqttService {
  IrsMqttService({
    required this.onMessageReceived,
    required this.onConnectionChanged,
    required this.onError,
    this.httpSender,
  });

  static const String _host = 'mbms.kmu.edu.tw';
  static const int _port = 1883;
  static const Duration _reconnectInterval = Duration(seconds: 10);
  static const Duration _maxReconnectInterval = Duration(seconds: 300);
  static const Duration _pingInterval = Duration(seconds: 30);
  static const int _maxMissedPings = 2;

  final void Function(IrsMqttMessage message)? onMessageReceived;
  final void Function(bool connected)? onConnectionChanged;
  final void Function(String)? onError;
  final IrsHttpMqttSender? httpSender;

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage?>>>? _subscription;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  int _missedPings = 0;
  int _reconnectAttempts = 0;
  bool _notifiedConnected = false;
  String? _lastUserId;
  String? _lastUserType;
  String? _lastClassId;
  String? _lastTeacherNo;
  AppLifecycleListener? _lifecycleListener;
  bool _isDisposed = false;
  bool _manualDisconnect = false;
  bool _isConnecting = false;

  /// 依原生 IRSActivity.java 規則轉換 ansUserId：
  /// 學生 = userId，非學生 (教師/測試) = "t$userId"
  static String resolveAnsUserId(String userId, String? userType) {
    if (userType == null || userType.isEmpty || userType == '學生') {
      return userId;
    }
    return userId.startsWith('t') ? userId : 't$userId';
  }

  /// 依原生 IRSActivity.java 規則轉換 ansUserName：
  /// 學生 = userName，非學生 (教師/測試) = "測試帳號($userName)"
  static String resolveAnsUserName(String userName, String? userType) {
    if (userType == null || userType.isEmpty || userType == '學生') {
      return userName;
    }
    return '測試帳號($userName)';
  }

  /// 依原生 IRSActivity.java 格式產生 clientId：{ansUserId}_{yyMMddHHmmss}
  /// 並嚴格限制長度 ≤ 23 字元（避免舊版 MQTT 3.1/3.1.1 Broker 拒絕連線）
  static String buildClientId({
    required String userId,
    String? userType,
  }) {
    final ansUserId = resolveAnsUserId(userId, userType);
    final formattedTime = DateFormat('yyMMddHHmmss').format(DateTime.now());
    final maxUidLen = 23 - 1 - formattedTime.length; // 10
    final shortUid = ansUserId.length > maxUidLen
        ? ansUserId.substring(ansUserId.length - maxUidLen)
        : ansUserId;
    return '${shortUid}_$formattedTime';
  }

  /// 連線到 MQTT Broker (tcp://mbms.kmu.edu.tw:1883)
  /// 對齊 Java IRSActivity.java: startReconnect() -> connect() -> onConnected -> subscribe
  /// [silent] 為 true 時（例如背景自動重連／前景恢復），連線失敗僅寫 log 不觸發 onError 避免狂噴 SnackBar
  Future<bool> connect({
    String? userId,
    String? userType,
    bool silent = false,
  }) async {
    final candidateUserId = (userId != null && userId.isNotEmpty)
        ? userId
        : _lastUserId;
    if (AppEnvironment.isWebSimulator ||
        ReviewDemoAccount.isDemoUser(candidateUserId)) {
      logger.d('[IrsMqtt] 示範／Web 模擬器模式已略過真實 MQTT 連線');
      return false;
    }
    if (_isDisposed || _isConnecting) return false;
    _isConnecting = true;
    _manualDisconnect = false;
    _stopReconnectTimer();
    if (userId != null && userId.isNotEmpty) {
      _lastUserId = userId;
      _lastUserType = userType;
    }
    final effectiveUserId = (userId != null && userId.isNotEmpty)
        ? userId
        : _lastUserId;
    final effectiveUserType = (userId != null && userId.isNotEmpty)
        ? userType
        : _lastUserType;

    try {
      await _subscription?.cancel();
      _subscription = null;
      // 清除舊 client 回呼再斷線，避免舊連線觸發 _onDisconnected 干擾重連計時器
      final oldClient = _client;
      _client = null;
      if (oldClient != null) {
        oldClient.onConnected = null;
        oldClient.onDisconnected = null;
        oldClient.onSubscribed = null;
        oldClient.onSubscribeFail = null;
        oldClient.disconnect();
      }
      _notifiedConnected = false;
      _stopPingTimer();

      final clientId = (effectiveUserId != null && effectiveUserId.isNotEmpty)
          ? buildClientId(userId: effectiveUserId, userType: effectiveUserType)
          : 'ikmu_flutter_${DateFormat('yyMMddHHmmss').format(DateTime.now())}';

      final client = MqttServerClient.withPort(_host, clientId, _port);
      client.secure = false;
      client.autoReconnect = false;
      client.keepAlivePeriod = 60; // 對齊 Java 預設 60s
      client.connectTimeoutPeriod = 10000;
      client.connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean();
      client.onConnected = () => _onConnected(client);
      client.onDisconnected = () => _onDisconnected(client);
      client.onSubscribed = _onSubscribed;
      client.onSubscribeFail = _onSubscribeFail;
      _client = client;

      await client.connect();

      final state = client.connectionStatus;
      if (state != null && state.state == MqttConnectionState.connected) {
        _reconnectAttempts = 0;
        _stopReconnectTimer();
        if (!_notifiedConnected) {
          _notifiedConnected = true;
          onConnectionChanged?.call(true);
          _startPingTimer();
          _setupLifecycleListener();
        }
        return true;
      } else {
        logger.w('[IrsMqttService] MQTT 連線失敗: ${state?.state}');
        if (!silent) {
          onError?.call('MQTT 連線失敗: ${state?.state}');
        }
        return false;
      }
    } catch (e) {
      logger.w('[IrsMqttService] MQTT 連線異常', error: e);
      if (!silent) {
        onError?.call('MQTT 連線異常: $e');
      }
      return false;
    } finally {
      _isConnecting = false;
    }
  }

  void _onConnected(MqttServerClient client) {
    if (_client != client) return;
    logger.d('[IrsMqttService] MQTT 已連線');
    _reconnectAttempts = 0;
    _stopReconnectTimer();
    if (!_notifiedConnected) {
      _notifiedConnected = true;
      onConnectionChanged?.call(true);
      _startPingTimer();
      _setupLifecycleListener();
    }
    // 連線成功後自動重訂閱上次的課程/老師（對齊 Java 重連機制）
    if (_lastClassId != null && _lastTeacherNo != null) {
      unawaited(_doSubscribe(classId: _lastClassId!, teacherNo: _lastTeacherNo!));
    }
  }

  bool get _hasActiveSubscriptionTarget =>
      (_lastClassId?.isNotEmpty ?? false) &&
      (_lastTeacherNo?.isNotEmpty ?? false);

  void _onDisconnected(MqttServerClient client) {
    if (_client != client) return;
    logger.d('[IrsMqttService] MQTT 已斷線');
    _notifiedConnected = false;
    _stopPingTimer();
    // 連線嘗試進行中由呼叫方決定是否排程重連，避免重複遞增退避次數與雙重重連計時器
    if (!_isDisposed &&
        !_manualDisconnect &&
        !_isConnecting &&
        _hasActiveSubscriptionTarget) {
      _scheduleReconnect();
    }
    onConnectionChanged?.call(false);
  }

  void _onSubscribed(String topic) {
    logger.d('[IrsMqttService] 已訂閱: $topic');
  }

  void _onSubscribeFail(String topic) {
    logger.w('[IrsMqttService] 訂閱失敗: $topic');
    onError?.call('訂閱失敗: $topic');
  }

  /// 內部訂閱方法（不重置 _lastClassId/_lastTeacherNo）
  Future<void> _doSubscribe({
    required String classId,
    required String teacherNo,
  }) async {
    final client = _client;
    if (client == null ||
        client.connectionStatus?.state != MqttConnectionState.connected) {
      onError?.call('MQTT 未連線');
      return;
    }

    final quickTopic = 'xnow_quick_${classId}_$teacherNo';
    final normalTopic = 'xnow_normal_${classId}_$teacherNo';
    const ansSuccessTopic = 'ansSuccess';

    try {
      await _subscription?.cancel();
      _subscription = null;

      client.subscribe(quickTopic, MqttQos.atLeastOnce);
      client.subscribe(normalTopic, MqttQos.atLeastOnce);
      client.subscribe(ansSuccessTopic, MqttQos.atLeastOnce);

      _subscription =
          client.updates?.listen((List<MqttReceivedMessage<MqttMessage?>> event) {
        for (final message in event) {
          final payloadMessage = message.payload;
          if (payloadMessage is MqttPublishMessage) {
            final payload = MqttPublishPayload.bytesToStringAsString(
              payloadMessage.payload.message,
            );
            logger.d(
              '[IrsMqttService] 收到訊息: ${message.topic} (len=${payload.length})',
            );
            final parsed = IrsMqttMessage.fromRaw(
              payload,
              topic: message.topic,
            );
            _onMessageReceived(parsed);
          }
        }
      });
    } catch (e) {
      onError?.call('訂閱題目失敗: $e');
    }
  }

  /// 訂閱 IRS 學生端三大主題 (對應 IRSActivity.java 第 271-273 行):
  /// 1. xnow_quick_{classId}_{teacherNo}
  /// 2. xnow_normal_{classId}_{teacherNo}
  /// 3. ansSuccess
  Future<void> subscribeToQuestion({
    required String classId,
    required String teacherNo,
  }) async {
    _lastClassId = classId;
    _lastTeacherNo = teacherNo;
    await _doSubscribe(classId: classId, teacherNo: teacherNo);
  }

  /// 收到題目後發送已讀回報 (msgType: "98")
  /// 對應 IRSActivity.java SendData4Type99，透過 HTTP POST URL_IRS_MQTTSEND 轉發
  Future<bool> sendQuestionReceipt({
    required String classId,
    required String teacherNo,
    required String questionId,
    required String questionType,
    required String ansUserId,
    required String os,
    required String version,
    required String token,
    required String device,
  }) async {
    final topic =
        questionType == '1' ? 'quick_${classId}_$teacherNo' : questionId;
    final payload = jsonEncode(<String, dynamic>{
      'msgType': '98',
      'userId': ansUserId,
      'questionId': questionId,
      'os': os,
      'version': version,
      'token': token,
      'device': device,
    });
    return _sendViaHttp(topic: topic, msg: payload, quid: questionId, msgType: '98');
  }

  /// 送出單題作答 (msgType: "1"，questionType "1"/"2"/"3"/"4")
  /// 對應 IRSActivity.java: 透過 HTTP POST URL_IRS_MQTTSEND 轉發
  /// - questionType == "1" (快問快答): topic = quick_{classId}_{teacherNo}
  /// - questionType == "2"/"3"/"4": topic = {questionId}
  Future<bool> sendAnswer({
    required String classId,
    required String teacherNo,
    required String questionId,
    required String questionType,
    required String ansUserId,
    required String ansUserName,
    required String answer,
  }) async {
    final isQuick = questionType == '1';
    final topic = isQuick ? 'quick_${classId}_$teacherNo' : questionId;
    final payload = jsonEncode(<String, dynamic>{
      'msgType': '1',
      'questionType': questionType,
      'userId': ansUserId,
      'userName': ansUserName,
      'answer': answer,
    });
    return _sendViaHttp(topic: topic, msg: payload, quid: questionId, msgType: '1');
  }

  /// 送出試卷多題作答 (msgType: "1", questionType: "99")
  /// 對應 IRSActivity.java SendData4Type99:
  /// ansList 格式為 [{"order": 1, "ans": "..."}]，多選以 "_" 連接
  Future<bool> sendExamPaperAnswers({
    required String questionId,
    required String ansUserId,
    required String ansUserName,
    required List<Map<String, dynamic>> ansList,
  }) async {
    final payload = jsonEncode(<String, dynamic>{
      'msgType': '1',
      'questionType': '99',
      'userId': ansUserId,
      'userName': ansUserName,
      'ansList': ansList,
    });
    return _sendViaHttp(topic: questionId, msg: payload, quid: questionId, msgType: '1');
  }

  /// 學生提問 (msgType: "3", topic: "stuask")
  /// 對應 IRSActivity.java btn23
  Future<bool> sendStudentAsk({
    required String classId,
    required String teacherNo,
    required String secno,
    required String ansUserId,
    required String ansUserName,
    required String content,
    bool anonymous = false,
  }) async {
    final payload = jsonEncode(<String, dynamic>{
      'msgType': '3',
      'userId': anonymous ? '000000000' : ansUserId,
      'userName': anonymous ? '匿名' : ansUserName,
      'content': content,
      'class_id': classId,
      'teacherno': teacherNo,
      'sec_no': secno,
    });
    return _sendViaHttp(topic: 'stuask', msg: payload, quid: '', msgType: '3');
  }

  Future<bool> _sendViaHttp({
    required String topic,
    required String msg,
    required String quid,
    String? msgType,
  }) async {
    final sender = httpSender;
    if (sender == null) {
      onError?.call('尚未設定 HTTP MQTT 轉發端點 (httpSender)');
      return false;
    }
    try {
      logger.d(
        '[IrsMqttService] HTTP MQTTSEND: topic=$topic, quid=$quid, msgType=$msgType, len=${msg.length}',
      );
      final ok = await sender(topic: topic, msg: msg, quid: quid, msgType: msgType);
      if (!ok) {
        onError?.call('送出失敗：伺服器未回傳成功');
      }
      return ok;
    } catch (e) {
      onError?.call('HTTP 送出異常: $e');
      return false;
    }
  }

  /// 取消訂閱
  Future<void> unsubscribe() async {
    _lastClassId = null;
    _lastTeacherNo = null;
    await _subscription?.cancel();
    _subscription = null;
  }

  /// 主動斷線（停止自動重連，之後仍可再次呼叫 connect）
  void disconnect() {
    _manualDisconnect = true;
    _notifiedConnected = false;
    _reconnectAttempts = 0;
    _stopReconnectTimer();
    _stopPingTimer();
    _removeLifecycleListener();
    unawaited(_subscription?.cancel());
    _subscription = null;
    final client = _client;
    if (client != null) {
      client.onConnected = null;
      client.onDisconnected = null;
      client.onSubscribed = null;
      client.onSubscribeFail = null;
      client.disconnect();
    }
    _client = null;
    onConnectionChanged?.call(false);
  }

  /// 永久釋放資源（供頁面 dispose 呼叫）
  void dispose() {
    _isDisposed = true;
    disconnect();
  }

  /// 檢查是否已連線
  bool get isConnected {
    final status = _client?.connectionStatus;
    return status != null && status.state == MqttConnectionState.connected;
  }

  // ========== 保活與重連機制（對齊 Java IRSActivity.java） ==========

  void _startPingTimer() {
    _stopPingTimer();
    _missedPings = 0;
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      if (_isDisposed || _client == null) {
        _stopPingTimer();
        return;
      }
      if (!isConnected) {
        _missedPings++;
        if (_missedPings >= _maxMissedPings) {
          logger.w('[IrsMqttService] Ping 失敗 $_missedPings 次，觸發重連');
          _stopPingTimer();
          _scheduleReconnect();
        }
      } else {
        _missedPings = 0;
      }
    });
  }

  void _stopPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = null;
    _missedPings = 0;
  }

  void _scheduleReconnect() {
    _stopReconnectTimer();
    if (_isDisposed || _manualDisconnect || !_hasActiveSubscriptionTarget) {
      return;
    }
    final exponent = _reconnectAttempts.clamp(0, 5);
    final delaySec = (_reconnectInterval.inSeconds * (1 << exponent))
        .clamp(_reconnectInterval.inSeconds, _maxReconnectInterval.inSeconds);
    if (_reconnectAttempts < 5) _reconnectAttempts++;
    logger.d('[IrsMqttService] 將於 $delaySec 秒後靜默嘗試重連...');
    _reconnectTimer = Timer(Duration(seconds: delaySec), () async {
      if (_isDisposed ||
          _manualDisconnect ||
          isConnected ||
          !_hasActiveSubscriptionTarget) {
        return;
      }
      // 背景自動重連採用 silent=true，避免無網路或切前景 DNS 尚未就緒時狂噴 SnackBar
      final ok = await connect(silent: true);
      if (!ok && !_isDisposed && !_manualDisconnect && _hasActiveSubscriptionTarget) {
        _scheduleReconnect();
      }
    });
  }

  void _stopReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void _setupLifecycleListener() {
    _removeLifecycleListener();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (!_isDisposed &&
            !_manualDisconnect &&
            !_isConnecting &&
            !isConnected &&
            _hasActiveSubscriptionTarget) {
          logger.d('[IrsMqttService] App 恢復前景，延遲 800ms 後靜默檢查連線...');
          _stopReconnectTimer();
          // 給系統網路／DNS 短暫喚醒時間，並以 silent=true 重連
          unawaited(
            Future<void>.delayed(const Duration(milliseconds: 800), () async {
              if (!_isDisposed &&
                  !_manualDisconnect &&
                  !_isConnecting &&
                  !isConnected &&
                  _hasActiveSubscriptionTarget) {
                final ok = await connect(silent: true);
                if (!ok &&
                    !_isDisposed &&
                    !_manualDisconnect &&
                    _hasActiveSubscriptionTarget) {
                  _scheduleReconnect();
                }
              }
            }),
          );
        }
      },
      onPause: () {
        // App 進背景時暫停自動重連計時器，避免背景耗電與累積錯誤
        _stopReconnectTimer();
      },
    );
  }

  void _removeLifecycleListener() {
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
  }

  void _onMessageReceived(IrsMqttMessage message) {
    // 收到任何訊息表示連線正常，重置 ping 計數
    _missedPings = 0;
    onMessageReceived?.call(message);
  }
}