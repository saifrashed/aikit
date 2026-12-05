import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aiphotokit/data/image_service.dart';
import 'package:aiphotokit/data/result_image.dart';
import 'package:aiphotokit/ui/compose/view_model/compose_viewmodel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('purchases_flutter');
  var balance = 0;
  var balanceChecks = 0;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    balance = 0;
    balanceChecks = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getVirtualCurrencies') {
            balanceChecks++;
            return {
              'all': {
                'CRD': {'balance': balance, 'name': 'Credits', 'code': 'CRD'},
              },
            };
          }
          return null;
        });
  });

  Future<File> photo() async {
    final directory = await Directory.systemTemp.createTemp('aikit-test-');
    addTearDown(() => directory.delete(recursive: true));
    return File('${directory.path}/photo.png')..writeAsBytesSync([1, 2, 3]);
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'free success skips credit checks and persists style and entitlement',
    () async {
      final requests = <http.Request>[];
      final service = ImageService(
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('{"url":"https://example.test/one.png"}', 200);
        }),
      );
      final model = ComposeViewmodel(imageService: service);

      expect(
        await model.submit('prompt', await photo(), themeId: 't', styleId: 's'),
        isTrue,
      );
      expect(balanceChecks, 0);
      expect(requests, hasLength(1));
      expect(await service.isFreeAvailable(), isFalse);
      final result = (await service.getImages()).single;
      expect(result.isFree, isTrue);
      expect(result.themeId, 't');
      expect(result.styleId, 's');

      await expectLater(
        service.edit(await photo(), 'again', isFree: true),
        throwsStateError,
      );
      expect(requests, hasLength(1));
    },
  );

  test('failure does not consume free entitlement', () async {
    final service = ImageService(
      client: MockClient((request) async => http.Response('failed', 500)),
    );
    await expectLater(
      service.edit(await photo(), 'prompt', isFree: true),
      throwsStateError,
    );
    expect(await service.isFreeAvailable(), isTrue);
    expect(await service.getImages(), isEmpty);
  });

  test(
    'photo edits use the free entitlement without a credit request',
    () async {
      final directory = await Directory.systemTemp.createTemp('aikit-test-');
      final file = File('${directory.path}/photo.png');
      addTearDown(() async {
        if (await file.exists()) await file.delete();
        await directory.delete();
      });
      await file.writeAsBytes([1, 2, 3]);
      var requests = 0;
      final service = ImageService(
        client: MockClient((request) async {
          requests++;
          expect(request.url.path, '/api/image/edit');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data'),
          );
          return http.Response('{"url":"https://example.test/edit.png"}', 200);
        }),
      );
      final model = ComposeViewmodel(imageService: service);
      expect(await model.submit('prompt', file), isTrue);
      expect(requests, 1);
      expect(balanceChecks, 0);
      expect(await ImageService().isFreeAvailable(), isFalse);
    },
  );

  test(
    'after free result, zero credits blocks and positive credits deduct once',
    () async {
      SharedPreferences.setMockInitialValues({'free_generation_used': true});
      final requests = <http.Request>[];
      final service = ImageService(
        customerId: () async => 'test-user',
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path == '/api/image/edit') {
            return http.Response(
              '{"url":"https://example.test/paid.png"}',
              200,
            );
          }
          return http.Response('{}', 200);
        }),
      );
      final model = ComposeViewmodel(imageService: service);
      expect(await model.submit('prompt', await photo()), isFalse);
      expect(requests, isEmpty);
      balance = 2;
      expect(await model.submit('prompt', await photo()), isTrue);
      expect(balanceChecks, 2);
      expect(requests, hasLength(2));
      expect((jsonDecode(requests.last.body) as Map)['adjustments'], {
        'CRD': -1,
      });
      expect((await service.getImages()).single.isFree, isFalse);
    },
  );

  test(
    'credit adjustment failure keeps the result and reports the failure',
    () async {
      SharedPreferences.setMockInitialValues({'free_generation_used': true});
      balance = 1;
      final service = ImageService(
        customerId: () async => 'test-user',
        client: MockClient(
          (request) async =>
              request.url.path == '/api/image/edit'
                  ? http.Response(
                    '{"url":"https://example.test/paid.png"}',
                    200,
                  )
                  : http.Response('failed', 500),
        ),
      );
      final model = ComposeViewmodel(imageService: service);
      await expectLater(
        model.submit('prompt', await photo()),
        throwsA(isA<CreditDeductionException>()),
      );
      expect(
        (await service.getImages()).single.url,
        'https://example.test/paid.png',
      );
    },
  );

  test('legacy and duplicate URLs retain distinct result metadata', () async {
    SharedPreferences.setMockInitialValues({
      'image_urls': ['https://example.test/same.png'],
    });
    final service = ImageService();
    await service.storeImage(
      const GeneratedImage(
        url: 'https://example.test/same.png',
        isFree: true,
        styleId: 'first',
      ),
    );
    await service.storeImage(
      const GeneratedImage(
        url: 'https://example.test/same.png',
        styleId: 'second',
      ),
    );
    final images = await service.getImages();
    expect(images.map((image) => image.styleId), ['second', 'first', null]);
    expect(images[1].isFree, isTrue);
    await service.deleteImage(images.first);
    expect((await service.getImages()).map((image) => image.styleId), [
      'first',
      null,
    ]);
    await service.deleteImage(images.last);
    expect((await service.getImages()).single.styleId, 'first');
  });

  testWidgets('free export is limited to 512px; paid export keeps dimensions', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(const ui.Rect.fromLTWH(0, 0, 1024, 256), ui.Paint());
      final original = await recorder.endRecording().toImage(1024, 256);
      final bytes =
          (await original.toByteData(
            format: ui.ImageByteFormat.png,
          ))!.buffer.asUint8List();
      original.dispose();
      for (final entry in [
        (free: true, width: 512, height: 128),
        (free: false, width: 1024, height: 256),
      ]) {
        final result = await encodeResultPng(bytes, isFree: entry.free);
        final codec = await ui.instantiateImageCodec(result);
        final image = (await codec.getNextFrame()).image;
        expect(image.width, entry.width);
        expect(image.height, entry.height);
        image.dispose();
        codec.dispose();
      }
    });
  });
}
