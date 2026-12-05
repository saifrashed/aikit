import 'dart:io';

import 'package:aiphotokit/data/style_model.dart';
import 'package:aiphotokit/data/theme_model.dart';
import 'package:flutter/material.dart';
import 'package:aiphotokit/data/image_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class ComposeViewmodel extends ChangeNotifier {
  ComposeViewmodel({
    required ImageService imageService,
    required this.themes,
    StyleModel? initialStyle,
    this.theme,
  }) : _imageService = imageService,
       _selectedStyle = initialStyle;

  final ImageService _imageService;
  ImageService get imageService => _imageService;

  final List<ThemeModel> themes;
  final ThemeModel? theme;

  // Balance
  int? _balance;
  int? get balance => _balance;

  // Selected style class
  StyleModel? _selectedStyle;
  StyleModel? get selectedStyle => _selectedStyle;

  set selectedStyle(StyleModel? value) {
    if (_selectedStyle == value) return;
    _selectedStyle = value;
    notifyListeners();
  }

  // Custom prompt
  String? _customPrompt;
  String? get customPrompt => _customPrompt;

  set customPrompt(String? value) {
    if (_customPrompt == value) return;
    _customPrompt = value;
    notifyListeners();
  }

  // Is Loading
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  set isLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> submit(
    String prompt, {
    File? file,
    String? themeId,
    String? styleId,
  }) async {
    if (isLoading) return false;
    isLoading = true;
    try {
      final isFree = await imageService.isFreeAvailable();
      if (!isFree && await getBalance() <= 0) return false;
      if (file == null) {
        await imageService.generate(
          prompt,
          isFree: isFree,
          themeId: themeId,
          styleId: styleId,
        );
      } else {
        await imageService.edit(
          file,
          prompt,
          isFree: isFree,
          themeId: themeId,
          styleId: styleId,
        );
      }
      return true;
    } finally {
      isLoading = false;
    }
  }

  Future<int> getBalance() async {
    await Purchases.invalidateVirtualCurrenciesCache();
    final virtualCurrencies = await Purchases.getVirtualCurrencies();
    final virtualCurrency = virtualCurrencies.all["CRD"];
    if (virtualCurrency == null) throw StateError('Credit balance unavailable');
    _balance = virtualCurrency.balance;
    notifyListeners();
    return _balance!;
  }
}
