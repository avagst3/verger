import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

/// App settings read from `assets/config/app_config.yaml`.
///
/// Build-time overrides (`--dart-define`) win over the YAML file:
/// `VERGER_API_URL`, `VERGER_SYNC_ENABLED`.
///
/// Google Sign-In ids are never in the YAML (it is committed): they come from
/// `--dart-define-from-file=config/google.json`, see `config/google.example.json`.
class AppConfig {
  static const assetPath = 'assets/config/app_config.yaml';

  final Uri apiBaseUrl;
  final Duration requestTimeout;
  final bool syncEnabled;
  final Duration syncInterval;
  final Duration syncDebounce;
  final bool updatesEnabled;
  final String? githubRepo;

  /// *Web application* OAuth client id: Google issues the ID token for it,
  /// and the server checks it (`GOOGLE_CLIENT_IDS` in verger_back).
  final String? googleServerClientId;

  /// iOS OAuth client id (unused on Android).
  final String? googleIosClientId;

  const AppConfig({
    required this.apiBaseUrl,
    this.requestTimeout = const Duration(seconds: 20),
    this.syncEnabled = true,
    this.syncInterval = const Duration(minutes: 15),
    this.syncDebounce = const Duration(seconds: 5),
    this.updatesEnabled = true,
    this.githubRepo = 'croustycrabe/verger',
    this.googleServerClientId,
    this.googleIosClientId,
  });

  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const _googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static Future<AppConfig> load([AssetBundle? bundle]) async {
    final text = await (bundle ?? rootBundle).loadString(assetPath);
    return AppConfig.fromYaml(text);
  }

  factory AppConfig.fromYaml(String text) {
    final root = loadYaml(text) as YamlMap? ?? YamlMap();
    final api = root['api'] as YamlMap? ?? YamlMap();
    final sync = root['sync'] as YamlMap? ?? YamlMap();
    final updates = root['updates'] as YamlMap? ?? YamlMap();

    const urlOverride = String.fromEnvironment('VERGER_API_URL');
    const syncOverride = String.fromEnvironment('VERGER_SYNC_ENABLED');
    const updatesOverride = String.fromEnvironment('VERGER_UPDATES_ENABLED');
    const githubRepoOverride = String.fromEnvironment('VERGER_GITHUB_REPO');
    final url = urlOverride.isNotEmpty
        ? urlOverride
        : api['base_url'] as String? ?? 'http://10.0.2.2:8000';
    final repo =
        (githubRepoOverride.isNotEmpty
                ? githubRepoOverride
                : updates['github_repo'] as String? ?? 'croustycrabe/verger')
            .trim();

    return AppConfig(
      // No trailing slash so paths can be appended ("/sync/pull").
      apiBaseUrl: Uri.parse(url.replaceAll(RegExp(r'/+$'), '')),
      requestTimeout: Duration(seconds: api['timeout_seconds'] as int? ?? 20),
      syncEnabled: syncOverride.isNotEmpty
          ? syncOverride == 'true'
          : sync['enabled'] as bool? ?? true,
      syncInterval: Duration(minutes: sync['interval_minutes'] as int? ?? 15),
      syncDebounce: Duration(seconds: sync['debounce_seconds'] as int? ?? 5),
      updatesEnabled: updatesOverride.isNotEmpty
          ? updatesOverride == 'true'
          : updates['enabled'] as bool? ?? true,
      githubRepo: repo.isEmpty ? null : repo,
      googleServerClientId: _googleServerClientId.isEmpty
          ? null
          : _googleServerClientId,
      googleIosClientId: _googleIosClientId.isEmpty ? null : _googleIosClientId,
    );
  }
}
