// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'irs_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_IrsQuestionnaire _$IrsQuestionnaireFromJson(Map<String, dynamic> json) =>
    _IrsQuestionnaire(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      isActive: json['isActive'] as bool,
      questionCount: (json['questionCount'] as num).toInt(),
      category: json['category'] as String?,
      targetAudience: json['targetAudience'] as String?,
      isSubmitted: json['isSubmitted'] as bool? ?? false,
    );

Map<String, dynamic> _$IrsQuestionnaireToJson(_IrsQuestionnaire instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'isActive': instance.isActive,
      'questionCount': instance.questionCount,
      'category': instance.category,
      'targetAudience': instance.targetAudience,
      'isSubmitted': instance.isSubmitted,
    };

_IrsQuestion _$IrsQuestionFromJson(Map<String, dynamic> json) => _IrsQuestion(
      id: json['id'] as String,
      questionnaireId: json['questionnaireId'] as String,
      sequence: (json['sequence'] as num).toInt(),
      content: json['content'] as String,
      type: $enumDecode(_$IrsQuestionTypeEnumMap, json['type']),
      options: (json['options'] as List<dynamic>)
          .map((e) => IrsOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      isRequired: json['isRequired'] as bool,
      description: json['description'] as String?,
      maxSelections: (json['maxSelections'] as num?)?.toInt(),
    );

Map<String, dynamic> _$IrsQuestionToJson(_IrsQuestion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'questionnaireId': instance.questionnaireId,
      'sequence': instance.sequence,
      'content': instance.content,
      'type': _$IrsQuestionTypeEnumMap[instance.type]!,
      'options': instance.options,
      'isRequired': instance.isRequired,
      'description': instance.description,
      'maxSelections': instance.maxSelections,
    };

const _$IrsQuestionTypeEnumMap = {
  IrsQuestionType.singleChoice: 'single',
  IrsQuestionType.multipleChoice: 'multiple',
  IrsQuestionType.textInput: 'text',
  IrsQuestionType.scale: 'scale',
};

_IrsOption _$IrsOptionFromJson(Map<String, dynamic> json) => _IrsOption(
      id: json['id'] as String,
      content: json['content'] as String,
      score: (json['score'] as num?)?.toInt(),
    );

Map<String, dynamic> _$IrsOptionToJson(_IrsOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'content': instance.content,
      'score': instance.score,
    };

_IrsSubmissionRequest _$IrsSubmissionRequestFromJson(
        Map<String, dynamic> json) =>
    _IrsSubmissionRequest(
      questionnaireId: json['questionnaireId'] as String,
      answers: (json['answers'] as List<dynamic>)
          .map((e) => IrsAnswer.fromJson(e as Map<String, dynamic>))
          .toList(),
      userId: json['userId'] as String?,
    );

Map<String, dynamic> _$IrsSubmissionRequestToJson(
        _IrsSubmissionRequest instance) =>
    <String, dynamic>{
      'questionnaireId': instance.questionnaireId,
      'answers': instance.answers,
      'userId': instance.userId,
    };

_IrsAnswer _$IrsAnswerFromJson(Map<String, dynamic> json) => _IrsAnswer(
      questionId: json['questionId'] as String,
      optionIds:
          (json['optionIds'] as List<dynamic>).map((e) => e as String).toList(),
      textAnswer: json['textAnswer'] as String?,
    );

Map<String, dynamic> _$IrsAnswerToJson(_IrsAnswer instance) =>
    <String, dynamic>{
      'questionId': instance.questionId,
      'optionIds': instance.optionIds,
      'textAnswer': instance.textAnswer,
    };

_IrsSubmissionResponse _$IrsSubmissionResponseFromJson(
        Map<String, dynamic> json) =>
    _IrsSubmissionResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      submissionId: json['submissionId'] as String?,
      score: (json['score'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$IrsSubmissionResponseToJson(
        _IrsSubmissionResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'submissionId': instance.submissionId,
      'score': instance.score,
    };

_IrsQuestionnaireDetail _$IrsQuestionnaireDetailFromJson(
        Map<String, dynamic> json) =>
    _IrsQuestionnaireDetail(
      questionnaire: IrsQuestionnaire.fromJson(
          json['questionnaire'] as Map<String, dynamic>),
      questions: (json['questions'] as List<dynamic>)
          .map((e) => IrsQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$IrsQuestionnaireDetailToJson(
        _IrsQuestionnaireDetail instance) =>
    <String, dynamic>{
      'questionnaire': instance.questionnaire,
      'questions': instance.questions,
    };

_IrsStudentClass _$IrsStudentClassFromJson(Map<String, dynamic> json) =>
    _IrsStudentClass(
      id: _readClassId(json, 'classId') == null
          ? ''
          : _parseStringKeyOrEmpty(_readClassId(json, 'classId')),
      name: _readClassName(json, 'className') == null
          ? ''
          : _parseStringKeyOrEmpty(_readClassName(json, 'className')),
      englishName: _parseStringKey(json['englishco']),
      teacherNo: _parseStringKey(json['teafno']),
      teacherName: _parseStringKey(json['teafnam']),
      seqno: _parseStringKey(json['seqno']),
      classRoom: _parseStringKey(json['classRoom']),
      startTime: _parseStringKey(json['startTime']),
      endTime: _parseStringKey(json['endTime']),
      teacherList: json['teacherList'] == null
          ? const []
          : _parseRealtimeTeacherList(json['teacherList']),
    );

Map<String, dynamic> _$IrsStudentClassToJson(_IrsStudentClass instance) =>
    <String, dynamic>{
      'classId': instance.id,
      'className': instance.name,
      'englishco': instance.englishName,
      'teafno': instance.teacherNo,
      'teafnam': instance.teacherName,
      'seqno': instance.seqno,
      'classRoom': instance.classRoom,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'teacherList': instance.teacherList,
    };

_IrsAnswerRecord _$IrsAnswerRecordFromJson(Map<String, dynamic> json) =>
    _IrsAnswerRecord(
      myScore: json['myScore'] == null ? 0 : _parseIntKey(json['myScore']),
      totalScore:
          json['totalScore'] == null ? 0 : _parseIntKey(json['totalScore']),
      questionId: _parseStringKey(json['questionId']),
      cono: _parseStringKey(json['cono']),
      courseName: _parseStringKey(json['courseName']),
      questionType: _parseStringKey(json['questionType']),
      description: _parseStringKey(json['description']),
      ansTime: _parseStringKey(json['ansTime']),
      teafNam: _parseStringKey(json['teafNam']),
      teafEnam: _parseStringKey(json['teafEnam']),
      imgPath: _parseStringKey(json['imgPath']),
      stdAnswer: _parseStringKey(json['stdAnswer']),
      myAnswer: _parseStringKey(json['myAnswer']),
      correct: _parseBoolKey(json['correct']),
      hideAns: _parseBoolKey(json['hideAns']),
      scoreDesc: _parseStringKey(json['scoreDesc']),
      optionList: _parseSubOptionList(json['optionList']),
      pid: _parseStringKey(json['pid']),
      askTime: _parseStringKey(json['askTime']),
      askDesc: _parseStringKey(json['askDesc']),
      replyContent: _parseStringKey(json['replyContent']),
      replied: _parseBoolKey(json['replied']),
    );

Map<String, dynamic> _$IrsAnswerRecordToJson(_IrsAnswerRecord instance) =>
    <String, dynamic>{
      'myScore': instance.myScore,
      'totalScore': instance.totalScore,
      'questionId': instance.questionId,
      'cono': instance.cono,
      'courseName': instance.courseName,
      'questionType': instance.questionType,
      'description': instance.description,
      'ansTime': instance.ansTime,
      'teafNam': instance.teafNam,
      'teafEnam': instance.teafEnam,
      'imgPath': instance.imgPath,
      'stdAnswer': instance.stdAnswer,
      'myAnswer': instance.myAnswer,
      'correct': instance.correct,
      'hideAns': instance.hideAns,
      'scoreDesc': instance.scoreDesc,
      'optionList': instance.optionList,
      'pid': instance.pid,
      'askTime': instance.askTime,
      'askDesc': instance.askDesc,
      'replyContent': instance.replyContent,
      'replied': instance.replied,
    };

_IrsExamDetail _$IrsExamDetailFromJson(Map<String, dynamic> json) =>
    _IrsExamDetail(
      description: json['description'] == null
          ? ''
          : _parseStringKeyOrEmpty(json['description']),
      teacherno: json['teacherno'] == null
          ? ''
          : _parseStringKeyOrEmpty(json['teacherno']),
      teafNam: json['teafNam'] == null
          ? ''
          : _parseStringKeyOrEmpty(json['teafNam']),
      teafEnam: _parseStringKey(json['teafEnam']),
      ansTime: json['ansTime'] == null
          ? ''
          : _parseStringKeyOrEmpty(json['ansTime']),
      totalScore:
          json['totalScore'] == null ? 0 : _parseIntKey(json['totalScore']),
      myScore: json['myScore'] == null ? 0 : _parseIntKey(json['myScore']),
      hideAns: json['hideAns'] == null
          ? false
          : _parseBoolKeyOrFalse(json['hideAns']),
      subquList: json['subquList'] == null
          ? const []
          : _parseSubQuestionList(json['subquList']),
    );

Map<String, dynamic> _$IrsExamDetailToJson(_IrsExamDetail instance) =>
    <String, dynamic>{
      'description': instance.description,
      'teacherno': instance.teacherno,
      'teafNam': instance.teafNam,
      'teafEnam': instance.teafEnam,
      'ansTime': instance.ansTime,
      'totalScore': instance.totalScore,
      'myScore': instance.myScore,
      'hideAns': instance.hideAns,
      'subquList': instance.subquList,
    };

_IrsSubQuestion _$IrsSubQuestionFromJson(Map<String, dynamic> json) =>
    _IrsSubQuestion(
      questionId: _parseStringKey(json['questionId']),
      questionType:
          json['questionType'] == null ? 2 : _parseIntKey(json['questionType']),
      description: json['description'] == null
          ? ''
          : _parseStringKeyOrEmpty(json['description']),
      optionList: _parseSubOptionList(json['optionList']),
      stdAnswer: _parseStringKey(json['stdAnswer']),
      myAnswer: _parseStringKey(json['myAnswer']),
      score: _parseNullableIntKey(json['score']),
      correct: json['correct'] == null
          ? false
          : _parseBoolKeyOrFalse(json['correct']),
      hideAns: json['hideAns'] == null
          ? false
          : _parseBoolKeyOrFalse(json['hideAns']),
      scoreDesc: _parseStringKey(json['scoreDesc']),
      imgPath: _parseStringKey(json['imgPath']),
    );

Map<String, dynamic> _$IrsSubQuestionToJson(_IrsSubQuestion instance) =>
    <String, dynamic>{
      'questionId': instance.questionId,
      'questionType': instance.questionType,
      'description': instance.description,
      'optionList': instance.optionList,
      'stdAnswer': instance.stdAnswer,
      'myAnswer': instance.myAnswer,
      'score': instance.score,
      'correct': instance.correct,
      'hideAns': instance.hideAns,
      'scoreDesc': instance.scoreDesc,
      'imgPath': instance.imgPath,
    };

_IrsSubOption _$IrsSubOptionFromJson(Map<String, dynamic> json) =>
    _IrsSubOption(
      optKey:
          json['optKey'] == null ? '' : _parseStringKeyOrEmpty(json['optKey']),
      optVal:
          json['optVal'] == null ? '' : _parseStringKeyOrEmpty(json['optVal']),
      correct: json['correct'] == null
          ? false
          : _parseBoolKeyOrFalse(json['correct']),
    );

Map<String, dynamic> _$IrsSubOptionToJson(_IrsSubOption instance) =>
    <String, dynamic>{
      'optKey': instance.optKey,
      'optVal': instance.optVal,
      'correct': instance.correct,
    };

_IrsRealtimeSubQuestion _$IrsRealtimeSubQuestionFromJson(
        Map<String, dynamic> json) =>
    _IrsRealtimeSubQuestion(
      subQuOrder:
          json['subQuOrder'] == null ? 0 : _parseIntKey(json['subQuOrder']),
      questionType: json['questionType'] == null
          ? '2'
          : _parseStringKeyOrEmpty(json['questionType']),
      description: json['description'] == null
          ? ''
          : _parseStringKeyOrEmpty(json['description']),
      options: _readRealtimeOptions(json, 'optionList') == null
          ? const []
          : _parseRealtimeOptionList(_readRealtimeOptions(json, 'optionList')),
      imgPath: _parseStringKey(json['imgPath']),
      imgFile: _parseStringKey(json['imgFile']),
    );

Map<String, dynamic> _$IrsRealtimeSubQuestionToJson(
        _IrsRealtimeSubQuestion instance) =>
    <String, dynamic>{
      'subQuOrder': instance.subQuOrder,
      'questionType': instance.questionType,
      'description': instance.description,
      'optionList': instance.options,
      'imgPath': instance.imgPath,
      'imgFile': instance.imgFile,
    };

_IrsRealtimeQuestion _$IrsRealtimeQuestionFromJson(Map<String, dynamic> json) =>
    _IrsRealtimeQuestion(
      id: _readRealtimeQuestionId(json, 'questionId') == null
          ? ''
          : _parseStringKeyOrEmpty(_readRealtimeQuestionId(json, 'questionId')),
      content: _readRealtimeContent(json, 'description') == null
          ? ''
          : _parseStringKeyOrEmpty(_readRealtimeContent(json, 'description')),
      type:
          json['questionType'] == null ? 2 : _parseIntKey(json['questionType']),
      options: _readRealtimeOptions(json, 'optionList') == null
          ? const []
          : _parseRealtimeOptionList(_readRealtimeOptions(json, 'optionList')),
      secno: json['secno'] == null ? '' : _parseStringKeyOrEmpty(json['secno']),
      answerTime: _readRealtimeAnswerTime(json, 'endTime') == null
          ? ''
          : _parseStringKeyOrEmpty(_readRealtimeAnswerTime(json, 'endTime')),
      imagePath: _parseStringKey(_readRealtimeImagePath(json, 'imgPath')),
      imgFile: _parseStringKey(json['imgFile']),
      subQuestions: _readRealtimeSubQuestions(json, 'subQuList') == null
          ? const []
          : _parseRealtimeSubQuestionList(
              _readRealtimeSubQuestions(json, 'subQuList')),
      seqList: _parseStringKey(json['seqList']),
      period: json['period'] == null ? 0 : _parseIntKey(json['period']),
    );

Map<String, dynamic> _$IrsRealtimeQuestionToJson(
        _IrsRealtimeQuestion instance) =>
    <String, dynamic>{
      'questionId': instance.id,
      'description': instance.content,
      'questionType': instance.type,
      'optionList': instance.options,
      'secno': instance.secno,
      'endTime': instance.answerTime,
      'imgPath': instance.imagePath,
      'imgFile': instance.imgFile,
      'subQuList': instance.subQuestions,
      'seqList': instance.seqList,
      'period': instance.period,
    };

_IrsRealtimeOption _$IrsRealtimeOptionFromJson(Map<String, dynamic> json) =>
    _IrsRealtimeOption(
      key: json['optKey'] == null ? '' : _parseStringKeyOrEmpty(json['optKey']),
      value:
          json['optVal'] == null ? '' : _parseStringKeyOrEmpty(json['optVal']),
    );

Map<String, dynamic> _$IrsRealtimeOptionToJson(_IrsRealtimeOption instance) =>
    <String, dynamic>{
      'optKey': instance.key,
      'optVal': instance.value,
    };

_IrsRealtimeTeacher _$IrsRealtimeTeacherFromJson(Map<String, dynamic> json) =>
    _IrsRealtimeTeacher(
      id: _readTeacherId(json, 'teacherNo') == null
          ? ''
          : _parseStringKeyOrEmpty(_readTeacherId(json, 'teacherNo')),
      name: _readTeacherName(json, 'teacherName') == null
          ? ''
          : _parseStringKeyOrEmpty(_readTeacherName(json, 'teacherName')),
      englishName: _parseStringKey(json['teafenam']),
      seqno: _parseStringKey(json['seqno']),
    );

Map<String, dynamic> _$IrsRealtimeTeacherToJson(_IrsRealtimeTeacher instance) =>
    <String, dynamic>{
      'teacherNo': instance.id,
      'teacherName': instance.name,
      'teafenam': instance.englishName,
      'seqno': instance.seqno,
    };

_IrsRealtimeSubmitRequest _$IrsRealtimeSubmitRequestFromJson(
        Map<String, dynamic> json) =>
    _IrsRealtimeSubmitRequest(
      classId: json['classId'] as String,
      studentId: json['studentId'] as String,
      teacherNo: json['teacherNo'] as String,
      secno: json['secno'] as String,
      username: json['username'] as String,
      answers: (json['answers'] as List<dynamic>)
          .map((e) => IrsRealtimeAnswer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$IrsRealtimeSubmitRequestToJson(
        _IrsRealtimeSubmitRequest instance) =>
    <String, dynamic>{
      'classId': instance.classId,
      'studentId': instance.studentId,
      'teacherNo': instance.teacherNo,
      'secno': instance.secno,
      'username': instance.username,
      'answers': instance.answers,
    };

_IrsRealtimeAnswer _$IrsRealtimeAnswerFromJson(Map<String, dynamic> json) =>
    _IrsRealtimeAnswer(
      questionId: json['questionId'] as String,
      optionIds:
          (json['optionIds'] as List<dynamic>).map((e) => e as String).toList(),
      textAnswer: json['textAnswer'] as String?,
    );

Map<String, dynamic> _$IrsRealtimeAnswerToJson(_IrsRealtimeAnswer instance) =>
    <String, dynamic>{
      'questionId': instance.questionId,
      'optionIds': instance.optionIds,
      'textAnswer': instance.textAnswer,
    };
