import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/estimate_models.dart';

const String defaultEstimatePortalUrl =
    'https://estimate-ai-portal-877129088835.asia-southeast1.run.app';
const int currentEstimateVersionCode = 3;
const String currentEstimateVersionName = '1.0.2';
const String defaultSigningCertSha256 =
    '0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200';

class BackendHealthResult {
  const BackendHealthResult({
    required this.healthy,
    required this.latencyMs,
    required this.hasVerifiedRelease,
    required this.message,
  });

  final bool healthy;
  final int latencyMs;
  final bool hasVerifiedRelease;
  final String message;
}

class UpdateService {
  UpdateService({
    http.Client? client,
    this.maxAttempts = 3,
    this.baseRetryDelay = const Duration(milliseconds: 600),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final int maxAttempts;
  final Duration baseRetryDelay;

  void _ensureHttps(String portalBaseUrl) {
    final baseUri = Uri.parse(portalBaseUrl);
    if (baseUri.scheme != 'https') {
      throw ArgumentError('Portal URL must use HTTPS.');
    }
  }

  Future<http.Response> _getWithRetry(
    Uri uri, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    Object? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final res = await _client.get(uri).timeout(timeout);
        if (res.statusCode >= 500 && attempt < maxAttempts) {
          lastError = Exception('Server returned HTTP ${res.statusCode}');
          await Future<void>.delayed(baseRetryDelay * attempt);
          continue;
        }
        return res;
      } catch (err) {
        lastError = err;
        if (attempt >= maxAttempts) {
          rethrow;
        }
        await Future<void>.delayed(baseRetryDelay * attempt);
      }
    }
    throw Exception('Request failed after $maxAttempts attempts: $lastError');
  }

  Future<BackendHealthResult> checkBackendHealth({
    String portalBaseUrl = defaultEstimatePortalUrl,
  }) async {
    _ensureHttps(portalBaseUrl);
    final uri = Uri.parse('$portalBaseUrl/api/health');
    final sw = Stopwatch()..start();
    final res = await _getWithRetry(uri, timeout: const Duration(seconds: 8));
    sw.stop();

    if (res.statusCode != 200) {
      return BackendHealthResult(
        healthy: false,
        latencyMs: sw.elapsedMilliseconds,
        hasVerifiedRelease: false,
        message: 'Backend health check returned HTTP ${res.statusCode}.',
      );
    }

    final map = jsonDecode(res.body) as Map<String, dynamic>;
    final ok = map['status'] == 'ok';
    final hasRel = (map['hasVerifiedRelease'] as bool?) ?? false;
    return BackendHealthResult(
      healthy: ok,
      latencyMs: sw.elapsedMilliseconds,
      hasVerifiedRelease: hasRel,
      message: ok
          ? 'Connected (${sw.elapsedMilliseconds} ms · Verified release ready: $hasRel)'
          : 'Server responded with unexpected health status.',
    );
  }

  Future<UpdateCheckResult> checkForUpdates({
    String portalBaseUrl = defaultEstimatePortalUrl,
    int currentVersionCode = currentEstimateVersionCode,
    String? signingCertSha256 = defaultSigningCertSha256,
  }) async {
    _ensureHttps(portalBaseUrl);

    final uri = Uri.parse('$portalBaseUrl/api/update-check').replace(
      queryParameters: {
        'currentVersionCode': '$currentVersionCode',
        if (signingCertSha256 != null && signingCertSha256.isNotEmpty)
          'signingCertSha256': signingCertSha256,
      },
    );

    final res = await _getWithRetry(uri, timeout: const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Update check failed (HTTP ${res.statusCode})');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return UpdateCheckResult.fromJson(map);
  }
}
