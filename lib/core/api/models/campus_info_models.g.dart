// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campus_info_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NewsListResponse _$NewsListResponseFromJson(Map<String, dynamic> json) =>
    _NewsListResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$NewsListResponseToJson(_NewsListResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_NewsDetailResponse _$NewsDetailResponseFromJson(Map<String, dynamic> json) =>
    _NewsDetailResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$NewsDetailResponseToJson(_NewsDetailResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_POIResponse _$POIResponseFromJson(Map<String, dynamic> json) => _POIResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$POIResponseToJson(_POIResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_GalleryResponse _$GalleryResponseFromJson(Map<String, dynamic> json) =>
    _GalleryResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$GalleryResponseToJson(_GalleryResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };
