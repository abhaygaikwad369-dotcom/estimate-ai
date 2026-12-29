import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/estimate_models.dart';

const String defaultEstimatePortalUrl =
    'https://estimate-ai-portal-877129088835.asia-southeast1.run.app';
const int currentEstimateVersionCode = 1;
const String currentEstimateVersionName = '1.0.0';

class UpdateService {
  UpdateService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<UpdateCheckResult> checkForUpdates({
    String portalBaseUrl = defaultEstimatePortalUrl,
    int currentVersionCode = currentEstimateVersionCode,
    String? signingCertSha256,
  }) async {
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
