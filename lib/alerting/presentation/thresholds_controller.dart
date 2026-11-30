import 'package:flutter/foundation.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../data/alert_api.dart';
import '../data/threshold_dto.dart';

class ThresholdsController extends ChangeNotifier {
  ThresholdsController(this._api, this._accountId);

  final AlertApi _api;
  final String _accountId;

  List<ThresholdDto> thresholds = const [];
  bool loading = false;
  String? errorKey;
  String? errorText;
  bool _disposed = false;

  bool get hasError => errorKey != null || errorText != null;

  String errorMessage(AppStrings s) => errorText ?? s.t(errorKey ?? 'errGeneric');

  ThresholdDto? forWaterPoint(String waterPointId) {
    for (final t in thresholds) {
      if (t.waterPointId == waterPointId) return t;
    }
    return null;
  }

  Future<void> load() async {
    loading = true;
    errorKey = null;
    errorText = null;
    notifyListeners();
    try {
      thresholds = await _api.getThresholds(_accountId);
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

  Future<String?> save(String waterPointId, double limit, AppStrings s) async {
    try {
      final saved = await _api.saveThreshold(
        accountId: _accountId,
        waterPointId: waterPointId,
        limitLitersPerHour: limit,
      );
      thresholds = [
        for (final t in thresholds)
          if (t.waterPointId != waterPointId) t,
        saved,
      ];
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