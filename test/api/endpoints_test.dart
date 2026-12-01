import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ikmu_flutter/core/api/endpoints/endpoints.dart';
import 'package:ikmu_flutter/core/api/kmu_client.dart';
import 'package:ikmu_flutter/core/constants/api_constants.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this._responder);

  final Map<String, dynamic> Function(RequestOptions options) _responder;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = jsonEncode(_responder(options));
    return ResponseBody.fromString(
      body,
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('API Endpoints & Paths (aligned with official iKMU 4.6.5 APK)', () {
    late Dio dio;
    late _RecordingAdapter adapter;
    late KmuClient client;
    late Endpoints endpoints;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: kKmuApiBaseUrl));
      adapter = _RecordingAdapter((options) {
        if (options.path.contains('getNewsList')) {
          return <String, dynamic>{
            'result': 'true',
            'reason': '',
            'items': [
              {'id': '1', 'title': '校園公告測試', 'publish_date': '2026-11-30'},
            ],
          };
        }
        if (options.path.contains('irsCurrentClass') ||
            options.path.contains('irsCurrentTeacherClass')) {
          return <String, dynamic>{
            'result': 'true',
            'reason': '',
            'items': [
              {
                'classId': 'C100',
                'className': '生理學',
                'teacherList': [
                  {'teacherNo': 'T10', 'teacherName': '張老師', 'seqno': '0099'},
                ],
              },
            ],
          };
        }
        return <String, dynamic>{'result': 'true', 'reason': 'ok', 'items': <dynamic>[]};
      });
      dio.httpClientAdapter = adapter;
      client = KmuClient(dio);
      endpoints = Endpoints(client);
    });

    test('No leading slash drops /appwsv3/ for logout, classroomUsage, irsStuAbnormal', () async {
      await client.logout();
      await endpoints.classroom.getUsage(roomId: 'CS201', date: '2026-11-30');
      await endpoints.irs.sendAbnormal(quid: 'Q1', status: '2', studentId: '115000001');

      expect(adapter.requests[0].uri.toString(), '${kKmuApiBaseUrl}logout');
      expect(
        adapter.requests[1].uri.path,
        '/appwsv3/getClassroomUsageByDate',
      );
      expect(
        adapter.requests[2].uri.toString(),
        '${kKmuApiBaseUrl}irs/stu/abnormal',
      );
    });

    test('getNewsList sends official p/f/s params and wraps List items safely', () async {
      final res = await endpoints.campusInfo.getNewsList(
        category: '2',
        page: 3,
        pageSize: 15,
      );

      expect(res, isNotNull);
      expect(res!.success, isTrue);
      expect(res.data?['items'], isA<List>());
      final req = adapter.requests.single;
      expect(req.queryParameters['p'], '3');
      expect(req.queryParameters['f'], '2');
      expect(req.queryParameters['s'], '15');
    });

    test('sendMqttMessage posts to mqttSend with only topic, msg, quid', () async {
      final ok = await endpoints.irs.sendMqttMessage(
        topic: 'Q123',
        msg: '{"msgType":"1"}',
        quid: 'Q123',
        msgType: '1',
      );

      expect(ok, isTrue);
      final req = adapter.requests.single;
      expect(req.uri.toString(), '${kKmuApiBaseUrl}mqttSend');
      final data = req.data as Map<String, dynamic>;
      expect(data.keys.toSet(), {'topic', 'msg', 'quid'});
    });

    test('getCurrentClasses routes student vs teacher endpoints', () async {
      await endpoints.irs.getCurrentClasses(userId: 'S001', userType: '學生');
      await endpoints.irs.getCurrentClasses(userId: 'T001', userType: '教職員');

      expect(
        adapter.requests[0].uri.toString(),
        '${kKmuApiBaseUrl}irsCurrentClass/S001',
      );
      expect(
        adapter.requests[1].uri.toString(),
        '${kKmuApiBaseUrl}irsCurrentTeacherClass/T001',
      );
    });

    test('requestPasswordReset posts esno and act=resetPwRequest to MyKMU', () async {
      final res = await endpoints.auth.requestPasswordReset(esno: ' 115029028 ');

      expect(res.success, isTrue);
      final req = adapter.requests.single;
      expect(req.uri.toString(), kKmuMyPortalUrl);
      expect(req.contentType, Headers.formUrlEncodedContentType);
      final data = req.data as Map<String, dynamic>;
      expect(data['esno'], '115029028');
      expect(data['act'], 'resetPwRequest');
    });
  });
}
