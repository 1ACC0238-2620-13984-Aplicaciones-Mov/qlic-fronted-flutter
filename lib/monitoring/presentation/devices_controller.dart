import 'package:flutter/foundation.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../data/device_api.dart';
import '../data/device_dto.dart';

class DevicesController extends ChangeNotifier {
  DevicesController(this._api, this._accountId);

  final DeviceApi _api;
  final String _accountId;

  List<DeviceDto> devices = const [];
  bool loading = false;
  String? errorKey;
  String? errorText;
  bool _disposed = false;

  bool get hasError => errorKey != null || errorText != null;

  String errorMessage(AppStrings s) => errorText ?? s.t(errorKey ?? 'errGeneric');

  int get onlineCount => devices.where((d) => d.status == 'ONLINE').length;

  List<String> get waterPointIds =>
      devices.map((d) => d.waterPointId).whereType<String>().toSet().toList();

  Future<void> load() async {
    loading = true;
    errorKey = null;
    errorText = null;
    notifyListeners();
    try {
      devices = await _api.getDevices(_accountId);
    } on ApiException catch (e) {
      errorText = e.message;
    } on NetworkException {
      errorKey = 'errNetwork';
    } catch (_) {
      errorKey = 'errGeneric';
    }
    loading = false;
    notifyListeners();
  }

  Future<String?> register({
    required String qrCodePayload,
    required String serialNumber,
    required String model,
    required AppStrings s,
  }) async {
    try {
      final device = await _api.registerDevice(
        qrCodePayload: qrCodePayload,
        serialNumber: serialNumber,
        model: model,
        accountId: _accountId,
      );
      devices = [...devices, device];
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on NetworkException {
      return s.t('errNetwork');
    } catch (_) {
      return s.t('errGeneric');
    }
  }

  Future<String?> assignWaterPoint(
      String deviceId,
      String waterPointId,
      AppStrings s,
      ) async {
    try {
      final updated = await _api.assignWaterPoint(deviceId, waterPointId);
      devices = [for (final d in devices) d.id == updated.id ? updated : d];
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on NetworkException {
      return s.t('errNetwork');
    } catch (_) {
      return s.t('errGeneric');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}