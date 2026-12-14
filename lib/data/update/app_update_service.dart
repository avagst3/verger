import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:verger/data/exceptions.dart';

/// Semantic version + optional Android `versionCode` (`+N`).
class AppVersion {
  final int major;
  final int minor;
  final int patch;
  final int? build;

  const AppVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.build,
  });

  String get name => '$major.$minor.$patch';

  /// Parses tags like `v2.0.1`, `2.0.1+5`, `0.1.3`.
  static AppVersion? tryParse(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.isEmpty) return null;

    int? build;
    final plusIdx = cleaned.indexOf('+');
    if (plusIdx >= 0) {
      build = int.tryParse(cleaned.substring(plusIdx + 1).trim());
      if (build == null) return null;
      cleaned = cleaned.substring(0, plusIdx);
    }

    // Strip pre-release suffix if present (e.g. 2.0.1-beta) only after checking.
    final dashIdx = cleaned.indexOf('-');
    if (dashIdx >= 0) return null;

    final parts = cleaned.split('.');
    if (parts.length < 2 || parts.length > 3) return null;
    final major = int.tryParse(parts[0]);
    final minor = int.tryParse(parts[1]);
    final patch = parts.length == 3 ? int.tryParse(parts[2]) : 0;
    if (major == null || minor == null || patch == null) return null;
    return AppVersion(major: major, minor: minor, patch: patch, build: build);
  }

  bool isNewerThan(AppVersion other) {
    if (major != other.major) return major > other.major;
    if (minor != other.minor) return minor > other.minor;
    if (patch != other.patch) return patch > other.patch;
    if (build != null && other.build != null) return build! > other.build!;
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch &&
      other.build == build;

  @override
  int get hashCode => Object.hash(major, minor, patch, build);

  @override
  String toString() => build == null ? name : '$name+$build';
}

/// Release metadata fetched from GitHub Releases.
class UpdateRelease {
  final String tagName;
  final AppVersion version;
  final String downloadUrl;
  final String assetName;
  final int? sizeBytes;
  final String notes;
  final String? htmlUrl;

  const UpdateRelease({
    required this.tagName,
    required this.version,
    required this.downloadUrl,
    required this.assetName,
    this.sizeBytes,
    this.notes = '',
    this.htmlUrl,
  });
}

enum InstallResult { started, permissionRequired }

abstract class UpdatePlatform {
  Future<AppVersion> getAppVersion();
  Future<InstallResult> installApk(String filePath);
}

class MethodChannelUpdatePlatform implements UpdatePlatform {
  static const _channel = MethodChannel('verger/updater');

  const MethodChannelUpdatePlatform();

  @override
  Future<AppVersion> getAppVersion() async {
    final map = await _channel.invokeMapMethod<String, dynamic>(
      'getAppVersion',
    );
    if (map == null) {
      throw const ValidationException('Version locale introuvable');
    }
    final name = map['versionName'] as String? ?? '0.0.0';
    final code = (map['versionCode'] as num?)?.toInt();
    final parsed = AppVersion.tryParse(name);
    if (parsed == null) {
      return AppVersion(major: 0, minor: 0, patch: 0, build: code);
    }
    return AppVersion(
      major: parsed.major,
      minor: parsed.minor,
      patch: parsed.patch,
      build: code ?? parsed.build,
    );
  }

  @override
  Future<InstallResult> installApk(String filePath) async {
    final status = await _channel.invokeMethod<String>('installApk', {
      'path': filePath,
    });
    return status == 'permission_required'
        ? InstallResult.permissionRequired
        : InstallResult.started;
  }
}

/// Checks GitHub Releases for newer Android APKs, downloads them with progress,
/// and triggers the native Android package installer.
class AppUpdateService {
  final String githubRepo;
  final http.Client _http;
  final UpdatePlatform _platform;
  final Future<Directory> Function() _tempDir;
  final bool _isAndroid;
  final Duration timeout;

  AppUpdateService({
    required this.githubRepo,
    http.Client? client,
    UpdatePlatform? platform,
    Future<Directory> Function()? tempDir,
    bool? isAndroid,
    this.timeout = const Duration(seconds: 15),
  }) : _http = client ?? http.Client(),
       _platform = platform ?? const MethodChannelUpdatePlatform(),
       _tempDir = tempDir ?? getTemporaryDirectory,
       _isAndroid = isAndroid ?? Platform.isAndroid;

  bool get isSupported => _isAndroid && githubRepo.trim().isNotEmpty;

  Future<AppVersion?> currentVersion() async {
    if (!_isAndroid) return null;
    try {
      return await _platform.getAppVersion();
    } on Object {
      return null;
    }
  }

  /// Checks `releases/latest` on GitHub. Returns `null` when up-to-date,
  /// unsupported, no release exists, or (when [throwOnError] is false) offline.
  Future<UpdateRelease?> checkForUpdate({bool throwOnError = false}) async {
    if (!isSupported) return null;
    try {
      final installed = await _platform.getAppVersion();
      final uri = Uri.parse(
        'https://api.github.com/repos/$githubRepo/releases/latest',
      );
      final response = await _http
          .get(
            uri,
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'verger-app',
            },
          )
          .timeout(timeout);

      if (response.statusCode == 404) return null;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ServerLinkException(
          'Impossible de vérifier les mises à jour (HTTP ${response.statusCode})',
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['draft'] == true || json['prerelease'] == true) return null;

      final tag = json['tag_name'] as String? ?? '';
      final remoteVersion = AppVersion.tryParse(tag);
      if (remoteVersion == null || !remoteVersion.isNewerThan(installed)) {
        return null;
      }

      final asset = _pickApkAsset(json['assets'] as List<dynamic>? ?? const []);
      if (asset == null) return null;

      return UpdateRelease(
        tagName: tag,
        version: remoteVersion,
        downloadUrl: asset['browser_download_url'] as String,
        assetName: asset['name'] as String,
        sizeBytes: (asset['size'] as num?)?.toInt(),
        notes: (json['body'] as String? ?? '').trim(),
        htmlUrl: json['html_url'] as String?,
      );
    } on Object catch (e) {
      if (!throwOnError) return null;
      if (e is AppException) rethrow;
      throw const ServerLinkException(
        'Impossible de vérifier les mises à jour : vérifiez votre connexion',
      );
    }
  }

  Map<String, dynamic>? _pickApkAsset(List<dynamic> assets) {
    Map<String, dynamic>? fallback;
    for (final raw in assets) {
      if (raw is! Map<String, dynamic>) continue;
      final name = (raw['name'] as String? ?? '').toLowerCase();
      final url = raw['browser_download_url'] as String?;
      if (!name.endsWith('.apk') || url == null || url.isEmpty) continue;
      if (!name.contains('debug')) return raw;
      fallback ??= raw;
    }
    return fallback;
  }

  /// Downloads [release]'s APK into `<tempDir>/updates/verger-update.apk`.
  Future<File> downloadApk(
    UpdateRelease release, {
    void Function(int received, int? total)? onProgress,
  }) async {
    final baseTemp = await _tempDir();
    final updatesDir = Directory(p.join(baseTemp.path, 'updates'));
    await updatesDir.create(recursive: true);

    final partFile = File(p.join(updatesDir.path, 'verger-update.apk.part'));
    final targetFile = File(p.join(updatesDir.path, 'verger-update.apk'));
    if (partFile.existsSync()) await partFile.delete();

    final request = http.Request('GET', Uri.parse(release.downloadUrl))
      ..headers['User-Agent'] = 'verger-app'
      ..headers['Accept'] = 'application/octet-stream';

    final response = await _http.send(request).timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerLinkException(
        'Téléchargement impossible (HTTP ${response.statusCode})',
      );
    }

    final total = response.contentLength ?? release.sizeBytes;
    var received = 0;
    final headerBytes = <int>[];
    final sink = partFile.openWrite();
    try {
      await for (final chunk in response.stream) {
        if (headerBytes.length < 4) {
          final take = (4 - headerBytes.length).clamp(0, chunk.length);
          headerBytes.addAll(chunk.take(take));
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }

    // APK files are ZIP archives starting with PK\x03\x04.
    final isZip =
        headerBytes.length >= 4 &&
        headerBytes[0] == 0x50 &&
        headerBytes[1] == 0x4B &&
        headerBytes[2] == 0x03 &&
        headerBytes[3] == 0x04;
    if (!isZip) {
      if (partFile.existsSync()) await partFile.delete();
      throw const ValidationException(
        'Le fichier téléchargé n’est pas un APK valide',
      );
    }

    if (targetFile.existsSync()) await targetFile.delete();
    return partFile.rename(targetFile.path);
  }

  Future<InstallResult> installApk(File apkFile) =>
      _platform.installApk(apkFile.path);
}
