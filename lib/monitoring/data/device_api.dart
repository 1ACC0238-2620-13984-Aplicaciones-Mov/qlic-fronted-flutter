import '../../core/network/api_client.dart';
import 'device_dto.dart';

class DeviceApi {
  DeviceApi(this._api);

  final ApiClient _api;

  Future<List<DeviceDto>> getDevices(String accountId) async {
    final json = await _api.get(
      '/api/v1/devices',
      query: {'accountId': accountId},
    ) as List<dynamic>;
    return json
        .map((e) => DeviceDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DeviceDto> registerDevice({
    required String qrCodePayload,
    required String serialNumber,
    required String model,
    required String accountId,
  }) async {
    final json = await _api.post(
      '/api/v1/devices',
      body: {
        'qrCodePayload': qrCodePayload,
        'serialNumber': serialNumber,
        'model': model,
        'accountId': accountId,
      },
    ) as Map<String, dynamic>;
    return DeviceDto.fromJson(json);
  }

  Future<DeviceDto> assignWaterPoint(String deviceId, String waterPointId) async {
    final json = await _api.patch(
      '/api/v1/devices/$deviceId/water-point',
      body: {'waterPointId': waterPointId},
    ) as Map<String, dynamic>;
    return DeviceDto.fromJson(json);
  }
}