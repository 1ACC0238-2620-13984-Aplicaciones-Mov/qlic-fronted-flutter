import '../../core/network/api_client.dart';
import 'terms_dto.dart';

class TermsApi {
  TermsApi(this._api);

  final ApiClient _api;

  Future<TermsDto> getCurrentTerms() async {
    final json = await _api.get('/api/v1/terms-of-service/current')
    as Map<String, dynamic>;
    return TermsDto.fromJson(json);
  }
}