import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:verger/core/app_config.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/update/app_update_service.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/views/common/app_update_dialog.dart';

class _FakeUpdatePlatform implements UpdatePlatform {
  final AppVersion version = const AppVersion(
    major: 2,
    minor: 0,
    patch: 0,
    build: 1,
  );
  InstallResult nextResult;
  final List<String> installedPaths = [];

  _FakeUpdatePlatform({this.nextResult = InstallResult.started});

  @override
  Future<AppVersion> getAppVersion() async => version;

  @override
  Future<InstallResult> installApk(String filePath) async {
    installedPaths.add(filePath);
    return nextResult;
  }
}

void main() {
  group('AppVersion', () {
    test('parses tags and compares semver + build numbers', () {
      expect(
        AppVersion.tryParse('v2.1.0'),
        const AppVersion(major: 2, minor: 1, patch: 0),
      );
      expect(
        AppVersion.tryParse('2.0.1+5'),
        const AppVersion(major: 2, minor: 0, patch: 1, build: 5),
      );
      expect(AppVersion.tryParse('v2.0.0-rc1'), isNull);

      final v200b1 = AppVersion.tryParse('2.0.0+1')!;
      final v200b2 = AppVersion.tryParse('2.0.0+2')!;
      final v200 = AppVersion.tryParse('v2.0.0')!;
      final v201 = AppVersion.tryParse('v2.0.1')!;

      expect(v201.isNewerThan(v200b1), isTrue);
      expect(v200b2.isNewerThan(v200b1), isTrue);
      expect(v200.isNewerThan(v200b1), isFalse);
      expect(v200b1.isNewerThan(v201), isFalse);
    });
  });

  group('AppConfig updates section', () {
    test('reads updates settings with defaults when omitted', () {
      final minimal = AppConfig.fromYaml('api:\n  base_url: https://x.test\n');
      expect(minimal.updatesEnabled, isTrue);
      expect(minimal.githubRepo, 'croustycrabe/verger');

      final custom = AppConfig.fromYaml('''
updates:
  enabled: false
  github_repo: owner/repo
''');
      expect(custom.updatesEnabled, isFalse);
      expect(custom.githubRepo, 'owner/repo');
    });
  });

  group('AppUpdateService', () {
    test('returns latest non-debug APK when remote tag is newer', () async {
      final client = MockClient((request) async {
        expect(
          request.url.toString(),
          'https://api.github.com/repos/croustycrabe/verger/releases/latest',
        );
        return http.Response(
          jsonEncode({
            'tag_name': 'v2.1.0',
            'body': '- Ajout des sauvegardes\n- Corrections',
            'html_url': 'https://github.com/croustycrabe/verger/releases/v2.1.0',
            'assets': [
              {
                'name': 'verger-debug.apk',
                'size': 1000,
                'browser_download_url': 'https://dl.test/verger-debug.apk',
              },
              {
                'name': 'verger-v2.1.0.apk',
                'size': 42000000,
                'browser_download_url': 'https://dl.test/verger-v2.1.0.apk',
              },
            ],
          }),
          200,
        );
      });

      final service = AppUpdateService(
        githubRepo: 'croustycrabe/verger',
        client: client,
        platform: _FakeUpdatePlatform(),
        isAndroid: true,
      );

      final release = await service.checkForUpdate();
      expect(release, isNotNull);
      expect(release!.version, const AppVersion(major: 2, minor: 1, patch: 0));
      expect(release.assetName, 'verger-v2.1.0.apk');
      expect(release.notes, contains('Ajout des sauvegardes'));
    });

    test('returns null when already up to date or 404', () async {
      var status = 200;
      final client = MockClient((_) async {
        if (status == 404) return http.Response('Not found', 404);
        return http.Response(
          jsonEncode({
            'tag_name': 'v2.0.0',
            'assets': [
              {
                'name': 'verger.apk',
                'browser_download_url': 'https://dl.test/verger.apk',
              },
            ],
          }),
          200,
        );
      });

      final service = AppUpdateService(
        githubRepo: 'croustycrabe/verger',
        client: client,
        platform: _FakeUpdatePlatform(),
        isAndroid: true,
      );

      expect(await service.checkForUpdate(), isNull);
      status = 404;
      expect(await service.checkForUpdate(throwOnError: true), isNull);
    });

    test('swallows errors by default and throws when throwOnError=true', () async {
      final client = MockClient(
        (_) async => throw const SocketException('offline'),
      );
      final service = AppUpdateService(
        githubRepo: 'croustycrabe/verger',
        client: client,
        platform: _FakeUpdatePlatform(),
        isAndroid: true,
      );

      expect(await service.checkForUpdate(), isNull);
      await expectLater(
        service.checkForUpdate(throwOnError: true),
        throwsA(isA<ServerLinkException>()),
      );
    });

    test('downloads valid APK bytes with progress and rejects non-ZIP', () async {
      final temp = Directory.systemTemp.createTempSync('verger_upd_test');
      addTearDown(() => temp.deleteSync(recursive: true));

      final fakeApk = Uint8List.fromList([0x50, 0x4B, 0x03, 0x04, 1, 2, 3, 4]);
      var serveBad = false;
      final client = MockClient.streaming((request, _) async {
        final bytes = serveBad
            ? Uint8List.fromList(utf8.encode('<html>error</html>'))
            : fakeApk;
        return http.StreamedResponse(
          Stream.value(bytes),
          200,
          contentLength: bytes.length,
        );
      });

      final platform = _FakeUpdatePlatform();
      final service = AppUpdateService(
        githubRepo: 'croustycrabe/verger',
        client: client,
        platform: platform,
        tempDir: () async => temp,
        isAndroid: true,
      );

      const release = UpdateRelease(
        tagName: 'v2.1.0',
        version: AppVersion(major: 2, minor: 1, patch: 0),
        downloadUrl: 'https://dl.test/verger.apk',
        assetName: 'verger.apk',
      );

      final progressEvents = <(int, int?)>[];
      final file = await service.downloadApk(
        release,
        onProgress: (r, t) => progressEvents.add((r, t)),
      );
      expect(file.existsSync(), isTrue);
      expect(file.readAsBytesSync(), fakeApk);
      expect(progressEvents, [(8, 8)]);

      expect(await service.installApk(file), InstallResult.started);
      expect(platform.installedPaths, [file.path]);

      serveBad = true;
      await expectLater(
        service.downloadApk(release),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('showAppUpdateDialog', () {
    setUpAll(() async {
      for (final (family, file) in [
        ('Roboto mono', 'assets/fonts/Roboto_Mono/static/RobotoMono-Regular.ttf'),
        (
          'Rubik mono one',
          'assets/fonts/Rubik_Mono_One/RubikMonoOne-Regular.ttf',
        ),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(file))).load();
      }
    });

    testWidgets(
      'downloads APK and handles permissionRequired then installs without re-downloading',
      (tester) async {
        final temp = Directory.systemTemp.createTempSync('verger_upd_ui');
        addTearDown(() => temp.deleteSync(recursive: true));

        var downloads = 0;
        final fakeApk = Uint8List.fromList([0x50, 0x4B, 0x03, 0x04, 9, 8, 7]);
        final client = MockClient.streaming((_, _) async {
          downloads++;
          return http.StreamedResponse(
            Stream.value(fakeApk),
            200,
            contentLength: fakeApk.length,
          );
        });

        final platform = _FakeUpdatePlatform(
          nextResult: InstallResult.permissionRequired,
        );
        final service = AppUpdateService(
          githubRepo: 'croustycrabe/verger',
          client: client,
          platform: platform,
          tempDir: () async => temp,
          isAndroid: true,
        );

        const release = UpdateRelease(
          tagName: 'v2.1.0',
          version: AppVersion(major: 2, minor: 1, patch: 0),
          downloadUrl: 'https://dl.test/verger.apk',
          assetName: 'verger.apk',
          sizeBytes: 10485760,
          notes: 'Nouvelles fonctionnalités',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: themeData,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showAppUpdateDialog(
                      context,
                      service: service,
                      release: release,
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Mise à jour disponible'), findsOneWidget);
        expect(find.text('Nouvelles fonctionnalités'), findsOneWidget);

        await tester.tap(find.text('Mettre à jour'));
        await tester.pump();
        for (var i = 0; i < 40 && platform.installedPaths.isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(find.text('Autorisation requise'), findsOneWidget);
        expect(downloads, 1);

        // User grants permission in Android Settings, returns, and taps Installer.
        platform.nextResult = InstallResult.started;
        await tester.tap(find.text('Installer'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(downloads, 1);
        expect(platform.installedPaths, hasLength(2));
        expect(find.text('Autorisation requise'), findsNothing);
      },
    );
  });
}
