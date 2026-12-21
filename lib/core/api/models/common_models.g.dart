// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'common_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApiResponse _$ApiResponseFromJson(Map<String, dynamic> json) => _ApiResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      errorCode: (json['errorCode'] as num?)?.toInt(),
      data: json['data'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ApiResponseToJson(_ApiResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'errorCode': instance.errorCode,
      'data': instance.data,
    };

_EmptyData _$EmptyDataFromJson(Map<String, dynamic> json) => _EmptyData();

Map<String, dynamic> _$EmptyDataToJson(_EmptyData instance) =>
    <String, dynamic>{};

_Pagination _$PaginationFromJson(Map<String, dynamic> json) => _Pagination(
      page: (json['page'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      hasNext: json['hasNext'] as bool,
      hasPrev: json['hasPrev'] as bool,
    );

Map<String, dynamic> _$PaginationToJson(_Pagination instance) =>
    <String, dynamic>{
      'page': instance.page,
      'pageSize': instance.pageSize,
      'total': instance.total,
      'totalPages': instance.totalPages,
      'hasNext': instance.hasNext,
      'hasPrev': instance.hasPrev,
    };

_DepartmentInfo _$DepartmentInfoFromJson(Map<String, dynamic> json) =>
    _DepartmentInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      collegeId: json['collegeId'] as String?,
      collegeName: json['collegeName'] as String?,
    );

Map<String, dynamic> _$DepartmentInfoToJson(_DepartmentInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'collegeId': instance.collegeId,
      'collegeName': instance.collegeName,
    };

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userType: json['userType'] as String,
      deptId: json['deptId'] as String?,
      deptName: json['deptName'] as String?,
      grade: json['grade'] as String?,
      classId: json['classId'] as String?,
      className: json['className'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
    );

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'userName': instance.userName,
      'userType': instance.userType,
      'deptId': instance.deptId,
      'deptName': instance.deptName,
      'grade': instance.grade,
      'classId': instance.classId,
      'className': instance.className,
      'email': instance.email,
      'phone': instance.phone,
      'avatar': instance.avatar,
    };

_LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) =>
    _LoginRequest(
      userId: json['userId'] as String,
      password: json['password'] as String,
      rememberMe: json['rememberMe'] as bool? ?? false,
      deviceId: json['deviceId'] as String?,
      deviceName: json['deviceName'] as String?,
    );

Map<String, dynamic> _$LoginRequestToJson(_LoginRequest instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'password': instance.password,
      'rememberMe': instance.rememberMe,
      'deviceId': instance.deviceId,
      'deviceName': instance.deviceName,
    };

_LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    _LoginResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      token: json['token'] as String?,
      userInfo: json['userInfo'] == null
          ? null
          : UserProfile.fromJson(json['userInfo'] as Map<String, dynamic>),
      expiresIn: (json['expiresIn'] as num?)?.toInt(),
    );

Map<String, dynamic> _$LoginResponseToJson(_LoginResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'token': instance.token,
      'userInfo': instance.userInfo,
      'expiresIn': instance.expiresIn,
    };
