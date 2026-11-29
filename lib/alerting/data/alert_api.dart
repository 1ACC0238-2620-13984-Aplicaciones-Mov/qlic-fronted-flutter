import '../../core/network/api_client.dart';
import 'alert_dto.dart';
import 'threshold_dto.dart';

class AlertApi {
  AlertApi(this._api);

  final ApiClient _api;

  Future<List<AlertDto>> getAlerts(String accountId) async {
    final json = await _api.get(
      '/api/v1/alerts',
      query: {'accountId': accountId},
    ) as List<dynamic>;
    return json
        .map((e) => AlertDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AlertDto> acknowledgeAlert({
    required String alertId,
    required String accountId,
    required String actionTaken,
  }) async {
    final json = await _api.patch(
      '/api/v1/alerts/$alertId/acknowledge',
      body: {'accountId': accountId, 'actionTaken': actionTaken},
    ) as Map<String, dynamic>;
    return AlertDto.fromJson(json);
  }

  Future<List<ThresholdDto>> getThresholds(String accountId) async {
    final json = await _api.get(
      '/api/v1/alerts/thresholds',
      query: {'accountId': accountId},
    ) as List<dynamic>;
    return json
        .map((e) => ThresholdDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ThresholdDto> saveThreshold({
    required String accountId,
    required String waterPointId,
    required double limitLitersPerHour,
  }) async {
    final json = await _api.put(
      '/api/v1/alerts/thresholds',
      body: {
        'accountId': accountId,
        'waterPointId': waterPointId,
        'period': 'HOURLY',
        'customLimitLitersPerHour': limitLitersPerHour,
      },
    ) as Map<String, dynamic>;
    return ThresholdDto.fromJson(json);
  }
}