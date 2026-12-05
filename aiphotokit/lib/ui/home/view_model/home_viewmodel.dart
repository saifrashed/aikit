import 'package:flutter/material.dart';
import 'package:aiphotokit/data/image_service.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required ImageService imageService})
    : _imageService = imageService {
    getImages();
  }

  final ImageService _imageService;
  ImageService get imageService => _imageService;

  List<GeneratedImage> _images = [];
  List<GeneratedImage> get images => _images;

  Future<void> getImages() async {
    try {
      _images = await _imageService.getImages();
      notifyListeners();
    } catch (error) {
      debugPrint("Could not fetch images");
    }
  }
}
