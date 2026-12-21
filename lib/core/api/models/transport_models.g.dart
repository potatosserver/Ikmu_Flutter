// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transport_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BusRoute _$BusRouteFromJson(Map<String, dynamic> json) => _BusRoute(
      id: json['id'] as String,
      name: json['name'] as String,
      shortName: json['shortName'] as String?,
      color: json['color'] as String?,
      direction: json['direction'] as String?,
      stops: (json['stops'] as List<dynamic>?)
              ?.map((e) => BusStop.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      firstBus: json['firstBus'] as String?,
      lastBus: json['lastBus'] as String?,
      interval: (json['interval'] as num?)?.toInt(),
    );

Map<String, dynamic> _$BusRouteToJson(_BusRoute instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'shortName': instance.shortName,
      'color': instance.color,
      'direction': instance.direction,
      'stops': instance.stops,
      'firstBus': instance.firstBus,
      'lastBus': instance.lastBus,
      'interval': instance.interval,
    };

_BusStop _$BusStopFromJson(Map<String, dynamic> json) => _BusStop(
      id: json['id'] as String,
      name: json['name'] as String,
      sequence: (json['sequence'] as num).toInt(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isMain: json['isMain'] as bool? ?? false,
      address: json['address'] as String?,
    );

Map<String, dynamic> _$BusStopToJson(_BusStop instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sequence': instance.sequence,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'isMain': instance.isMain,
      'address': instance.address,
    };

_BusRealtime _$BusRealtimeFromJson(Map<String, dynamic> json) => _BusRealtime(
      routeId: json['routeId'] as String,
      stopId: json['stopId'] as String,
      stopName: json['stopName'] as String,
      estimateTime: (json['estimateTime'] as num?)?.toInt(),
      distance: (json['distance'] as num?)?.toInt(),
      busPlate: json['busPlate'] as String?,
      direction: json['direction'] as String?,
      updatedAt: json['updatedAt'] as String?,
      isArriving: json['isArriving'] as bool? ?? false,
    );

Map<String, dynamic> _$BusRealtimeToJson(_BusRealtime instance) =>
    <String, dynamic>{
      'routeId': instance.routeId,
      'stopId': instance.stopId,
      'stopName': instance.stopName,
      'estimateTime': instance.estimateTime,
      'distance': instance.distance,
      'busPlate': instance.busPlate,
      'direction': instance.direction,
      'updatedAt': instance.updatedAt,
      'isArriving': instance.isArriving,
    };

_BusRouteResponse _$BusRouteResponseFromJson(Map<String, dynamic> json) =>
    _BusRouteResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$BusRouteResponseToJson(_BusRouteResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_BusRealtimeResponse _$BusRealtimeResponseFromJson(Map<String, dynamic> json) =>
    _BusRealtimeResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$BusRealtimeResponseToJson(
        _BusRealtimeResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_BusStopResponse _$BusStopResponseFromJson(Map<String, dynamic> json) =>
    _BusStopResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      stops: (json['stops'] as List<dynamic>?)
              ?.map((e) => BusStop.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$BusStopResponseToJson(_BusStopResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'stops': instance.stops,
    };

_BikeStationResponse _$BikeStationResponseFromJson(Map<String, dynamic> json) =>
    _BikeStationResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$BikeStationResponseToJson(
        _BikeStationResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_TrafficInfo _$TrafficInfoFromJson(Map<String, dynamic> json) => _TrafficInfo(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      type: json['type'] as String?,
      location: json['location'] as String?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      severity: json['severity'] as String?,
      source: json['source'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$TrafficInfoToJson(_TrafficInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'type': instance.type,
      'location': instance.location,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'severity': instance.severity,
      'source': instance.source,
      'updatedAt': instance.updatedAt,
    };

_TrafficInfoResponse _$TrafficInfoResponseFromJson(Map<String, dynamic> json) =>
    _TrafficInfoResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$TrafficInfoResponseToJson(
        _TrafficInfoResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_MetroStation _$MetroStationFromJson(Map<String, dynamic> json) =>
    _MetroStation(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['nameEn'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      line: json['line'] as String,
      sequence: (json['sequence'] as num).toInt(),
      address: json['address'] as String?,
      transfer: json['transfer'] as String?,
    );

Map<String, dynamic> _$MetroStationToJson(_MetroStation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameEn': instance.nameEn,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'line': instance.line,
      'sequence': instance.sequence,
      'address': instance.address,
      'transfer': instance.transfer,
    };

_MetroRealtime _$MetroRealtimeFromJson(Map<String, dynamic> json) =>
    _MetroRealtime(
      lineId: json['lineId'] as String,
      lineName: json['lineName'] as String,
      stationId: json['stationId'] as String,
      stationName: json['stationName'] as String,
      tripHeadSign: json['tripHeadSign'] as String,
      destinationStationId: json['destinationStationId'] as String,
      destinationStationName: json['destinationStationName'] as String,
      estimateTime: (json['estimateTime'] as num).toInt(),
      serviceStatus: (json['serviceStatus'] as num).toInt(),
      srcUpdateTime: json['srcUpdateTime'] as String?,
    );

Map<String, dynamic> _$MetroRealtimeToJson(_MetroRealtime instance) =>
    <String, dynamic>{
      'lineId': instance.lineId,
      'lineName': instance.lineName,
      'stationId': instance.stationId,
      'stationName': instance.stationName,
      'tripHeadSign': instance.tripHeadSign,
      'destinationStationId': instance.destinationStationId,
      'destinationStationName': instance.destinationStationName,
      'estimateTime': instance.estimateTime,
      'serviceStatus': instance.serviceStatus,
      'srcUpdateTime': instance.srcUpdateTime,
    };

_LRTStation _$LRTStationFromJson(Map<String, dynamic> json) => _LRTStation(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['nameEn'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      sequence: (json['sequence'] as num).toInt(),
      address: json['address'] as String?,
    );

Map<String, dynamic> _$LRTStationToJson(_LRTStation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameEn': instance.nameEn,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'sequence': instance.sequence,
      'address': instance.address,
    };
