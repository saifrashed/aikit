import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeneratedImage {
  const GeneratedImage({
    required this.url,
    this.recordId,
    this.themeId,
    this.styleId,
    this.isFree = false,
  });

  final String url;
  final String? recordId;
  final String? themeId;
  final String? styleId;
  final bool isFree;
}

class CreditDeductionException implements Exception {
  @override
  String toString() =>
      'Your image was saved to Results, but the credit charge failed. '
      'Please contact support before generating again.';
}

class ImageService {
  ImageService({http.Client? client, Future<String> Function()? customerId})
    : _client = client ?? http.Client(),
      _customerId = customerId ?? _getCustomerId;

  final http.Client _client;
  final Future<String> Function() _customerId;
  bool _generating = false;
  int _nextRecord = 0;
  static const _freeUsedKey = 'free_generation_used';
  static const _recordsKey = 'image_results';

  static Future<String> _getCustomerId() async =>
      (await Purchases.getCustomerInfo()).originalAppUserId;

  Future<bool> isFreeAvailable() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_freeUsedKey) ?? false);
  }

  Future<void> storeImage(GeneratedImage image) async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_recordsKey) ?? [];
    records.add(
      jsonEncode({
        'id': '${DateTime.now().microsecondsSinceEpoch}_${_nextRecord++}',
        'url': image.url,
        'themeId': image.themeId,
        'styleId': image.styleId,
        'isFree': image.isFree,
      }),
    );
    if (!await prefs.setStringList(_recordsKey, records)) {
      throw StateError('Could not save result');
    }
  }

  Future<List<GeneratedImage>> getImages() async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_recordsKey) ?? [];
    final legacyUrls = prefs.getStringList('image_urls') ?? [];
    return [
      ...records.reversed.map((raw) {
        final details = jsonDecode(raw) as Map<String, dynamic>;
        return GeneratedImage(
          recordId: details['id'] as String,
          url: details['url'] as String,
          themeId: details['themeId'] as String?,
          styleId: details['styleId'] as String?,
          isFree: details['isFree'] as bool,
        );
      }),
      ...legacyUrls.reversed.map((url) => GeneratedImage(url: url)),
    ];
  }

  Future<void> deleteImage(GeneratedImage image) async {
    final prefs = await SharedPreferences.getInstance();
    if (image.recordId == null) {
      final urls = prefs.getStringList('image_urls') ?? [];
      urls.remove(image.url);
      if (!await prefs.setStringList('image_urls', urls)) {
        throw StateError('Could not delete result');
      }
      return;
    }
    final records = prefs.getStringList(_recordsKey) ?? [];
    records.removeWhere(
      (raw) =>
          (jsonDecode(raw) as Map<String, dynamic>)['id'] == image.recordId,
    );
    if (!await prefs.setStringList(_recordsKey, records)) {
      throw StateError('Could not delete result');
    }
  }

  Future<String> generate(
    String prompt, {
    required bool isFree,
    String? themeId,
    String? styleId,
  }) => _runGeneration(
    isFree: isFree,
    themeId: themeId,
    styleId: styleId,
    request:
        () => _client.post(
          Uri.parse(
            'https://image-production-68ec.up.railway.app/api/image/create',
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'prompt': prompt}),
        ),
  );

  Future<String> edit(
    File file,
    String prompt, {
    required bool isFree,
    String? themeId,
    String? styleId,
  }) => _runGeneration(
    isFree: isFree,
    themeId: themeId,
    styleId: styleId,
    request: () async {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'https://image-production-68ec.up.railway.app/api/image/edit',
        ),
      );
      request.fields['prompt'] = prompt;
      if (!await file.exists()) throw StateError('Photo file not found');
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          file.path,
          filename: file.path.split('/').last,
          contentType: MediaType('image', 'png'),
        ),
      );
      return http.Response.fromStream(await _client.send(request));
    },
  );

  Future<String> _runGeneration({
    required bool isFree,
    required Future<http.Response> Function() request,
    String? themeId,
    String? styleId,
  }) async {
    if (_generating) throw StateError('Generation already in progress');
    _generating = true;
    try {
      if (isFree && !await isFreeAvailable()) {
        throw StateError('Free generation has already been used');
      }
      final userId = isFree ? null : await _customerId();
      final response = await request();
      if (response.statusCode != 200) {
        throw StateError('Generation failed (${response.statusCode})');
      }
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      final url = result['url'] as String?;
      if (url == null || url.isEmpty) throw StateError('No image URL returned');

      if (isFree) {
        final prefs = await SharedPreferences.getInstance();
        if (!await prefs.setBool(_freeUsedKey, true)) {
          throw StateError('Could not save free generation status');
        }
      }
      await storeImage(
        GeneratedImage(
          url: url,
          themeId: themeId,
          styleId: styleId,
          isFree: isFree,
        ),
      );
      if (userId != null) await _deductCredit(userId);
      return url;
    } finally {
      _generating = false;
    }
  }

  Future<void> _deductCredit(String userId) async {
    late final http.Response response;
    try {
      response = await _client.post(
        Uri.parse(
          'https://sdasavfju5wbczf37helj63kaa0xjndb.lambda-url.us-east-1.on.aws/',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'apiKey': 'sk_DqzGEzBcnEmQlbhqEwbcrPYBDHvOX',
          'projectId': 'proj980b9d92',
          'customerId': userId,
          'adjustments': {'CRD': -1},
        }),
      );
    } on http.ClientException {
      throw CreditDeductionException();
    } on SocketException {
      throw CreditDeductionException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CreditDeductionException();
    }
  }
}
