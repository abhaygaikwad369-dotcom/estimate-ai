import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/estimate_models.dart';

const String defaultEstimatePortalUrl =
    'https://estimate-ai-portal-877129088835.asia-southeast1.run.app';
const int currentEstimateVersionCode = 2;
const String currentEstimateVersionName = '1.0.1';
const String defaultSigningCertSha256 =
    '0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200';

class UpdateService {
  UpdateService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<UpdateCheckResult> checkForUpdates({
    String portalBaseUrl = defaultEstimatePortalUrl,
    int currentVersionCode = currentEstimateVersionCode,
    String? signingCertSha256 = defaultSigningCertSha256,
  }) async {
    final baseUri = Uri.parse(portalBaseUrl);
    if (baseUri.scheme != 'https') {
      throw ArgumentError('Update portal URL must use HTTPS.');
    }

    final uri = Uri.parse('$portalBaseUrl/api/update-check').replace(
      queryParameters: {
        'currentVersionCode': '$currentVersionCode',
        if (signingCertSha256 != null && signingCertSha256.isNotEmpty)
          'signingCertSha256': signingCertSha256,
      },
    );

    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Update check failed (HTTP ${res.statusCode})');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return UpdateCheckResult.fromJson(map);
  }
}
