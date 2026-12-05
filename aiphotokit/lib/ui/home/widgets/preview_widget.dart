import 'package:aiphotokit/data/image_service.dart';
import 'package:aiphotokit/data/result_image.dart';
import 'package:aiphotokit/data/style_model.dart';
import 'package:aiphotokit/data/theme_model.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:aiphotokit/ui/core/snackbar.dart';
import 'package:aiphotokit/ui/home/view_model/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class PreviewWidget extends StatefulWidget {
  const PreviewWidget({
    super.key,
    required this.viewModel,
    required this.image,
  });

  final HomeViewModel viewModel;
  final GeneratedImage image;

  @override
  State<PreviewWidget> createState() => _PreviewWidgetState();
}

class _PreviewWidgetState extends State<PreviewWidget> {
  static const _photos = MethodChannel('aiphotokit/photos');
  bool _busy = false;
  late final Future<Uint8List> _previewBytes = _imageBytes();

  Future<Uint8List> _imageBytes() async {
    final response = await http.get(Uri.parse(widget.image.url));
    if (response.statusCode != 200) {
      throw StateError('Could not download image (${response.statusCode})');
    }

    return encodeResultPng(response.bodyBytes, isFree: widget.image.isFree);
  }

  Future<void> _perform(Future<void> Function(Uint8List) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await _imageBytes();
      if (!mounted) return;
      await action(bytes);
    } catch (error) {
      debugPrint('Could not use result: $error');
      if (mounted) showSnackBar(context, 'Could not use image: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() => _perform((bytes) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'image/png')],
        fileNameOverrides: ['image.png'],
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  });

  Future<void> _save() => _perform((bytes) async {
    await _photos.invokeMethod<void>('saveImage', bytes);
    if (mounted) showSnackBar(context, 'Saved to Photos');
  });

  Future<void> _delete() async {
    try {
      await widget.viewModel.imageService.deleteImage(widget.image);
      await widget.viewModel.getImages();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      debugPrint('Could not remove result: $error');
      if (mounted) showSnackBar(context, 'Could not remove result');
    }
  }

  @override
  Widget build(BuildContext context) {
    // final provider = context.read<ThemeProvider>();
    // ThemeModel? theme;
    // StyleModel? style;
    // for (final candidate in provider.themes) {
    //   if (candidate.id == widget.image.themeId) {
    //     theme = candidate;
    //     for (final item in candidate.styles) {
    //       if (item.id == widget.image.styleId) style = item;
    //     }
    //     break;
    //   }
    // }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        actions: [
          IconButton(
            tooltip: 'Remove from Results',
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child:
                        widget.image.isFree
                            ? FutureBuilder<Uint8List>(
                              future: _previewBytes,
                              builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  return const Text('Failed to load image');
                                }
                                if (!snapshot.hasData) {
                                  return const CircularProgressIndicator();
                                }
                                return Image.memory(
                                  snapshot.data!,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                );
                              },
                            )
                            : Image.network(
                              widget.image.url,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              errorBuilder:
                                  (_, error, stackTrace) =>
                                      const Text('Failed to load image'),
                            ),
                  ),
                ),
              ),
              if (widget.image.isFree) const Text('Free preview'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _share,
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
