import 'package:aiphotokit/data/style_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class StylePreviewWidget extends StatefulWidget {
  const StylePreviewWidget({
    super.key,
    required this.style,
    required this.themeId,
  });

  final StyleModel style;
  final String themeId;

  @override
  State<StylePreviewWidget> createState() => _StylePreviewWidgetState();
}

class _StylePreviewWidgetState extends State<StylePreviewWidget> {
  bool _showComparison = false;

  String get _originalImagePath =>
      'assets/themes/${widget.themeId}/original.jpeg';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () {
            HapticFeedback.heavyImpact();
            context.go('/');
          },
        ),
        title: Text(widget.style.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child:
                    _showComparison
                        ? _buildComparisonView()
                        : _buildSingleImageView(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed:
                      () => setState(() => _showComparison = !_showComparison),
                  icon: Icon(
                    _showComparison
                        ? CupertinoIcons.eye_slash
                        : CupertinoIcons.eye,
                  ),
                  label: Text(
                    _showComparison ? 'Hide Original' : 'Show Original',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    context.go('/compose', extra: widget.style);
                  },
                  icon: const Icon(CupertinoIcons.sparkles),
                  label: const Text(
                    'Use This Style',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSingleImageView() {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          widget.style.imageUrl,
          fit: BoxFit.contain,
          errorBuilder:
              (context, error, stackTrace) =>
                  const Text('Failed to load image'),
        ),
      ),
    );
  }

  Widget _buildComparisonView() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Original Photo', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              _originalImagePath,
              fit: BoxFit.contain,
              errorBuilder:
                  (context, error, stackTrace) =>
                      const Text('Original photo not found'),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Generated Result',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              widget.style.imageUrl,
              fit: BoxFit.contain,
              errorBuilder:
                  (context, error, stackTrace) =>
                      const Text('Failed to load image'),
            ),
          ),
        ],
      ),
    );
  }
}
