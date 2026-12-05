import 'dart:async';
import 'dart:io';

import 'package:aiphotokit/ui/core/fonts.dart';
import 'package:aiphotokit/ui/core/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:aiphotokit/ui/compose/view_model/compose_viewmodel.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:provider/provider.dart';

class ComposeScreen extends StatefulWidget {
  const ComposeScreen({super.key, required this.viewModel});

  final ComposeViewmodel viewModel;

  @override
  ComposeScreenState createState() => ComposeScreenState();
}

class ComposeScreenState extends State<ComposeScreen> {
  ComposeViewmodel get viewModel => widget.viewModel;

  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  Timer? _loadingMessageTimer;
  int _loadingMessageIndex = 0;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_updateLoadingTimer);
  }

  void _updateLoadingTimer() {
    if (viewModel.isLoading && _loadingMessageTimer == null) {
      _loadingMessageIndex = 0;
      _loadingMessageTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (mounted) setState(() => _loadingMessageIndex++);
      });
    } else if (!viewModel.isLoading) {
      _loadingMessageTimer?.cancel();
      _loadingMessageTimer = null;
    }
  }

  Future<void> _pickImage(BuildContext context) async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _selectedImage = pickedFile;
        });

        HapticFeedback.heavyImpact();
      }
    } catch (e) {
      if (context.mounted) showSnackBar(context, 'Please select an image');
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> showPaywall() async {
    HapticFeedback.heavyImpact();
    final offerings = await Purchases.getOfferings();
    final offering = offerings.getOffering("credits");
    if (offering == null) throw StateError('Credits offering unavailable');
    await RevenueCatUI.presentPaywall(offering: offering);
    await viewModel.getBalance();
  }

  Future<void> _submit(String prompt, File file) async {
    final theme = viewModel.theme;
    try {
      final generated = await viewModel.submit(
        prompt,
        file,
        themeId: theme?.id,
        styleId: viewModel.selectedStyle?.id,
      );
      if (!mounted) return;
      if (generated) {
        context.go('/gallery');
      } else {
        await showPaywall();
      }
    } catch (error) {
      debugPrint('Could not generate image: $error');
      if (mounted) showSnackBar(context, error.toString());
    }
  }

  @override
  void dispose() {
    viewModel.removeListener(_updateLoadingTimer);
    _loadingMessageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;

        return PopScope(
          canPop: !viewModel.isLoading,
          child: Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: Text(
                viewModel.selectedStyle?.title ?? '',
                style: FontStyles.bodyLargeLight.copyWith(
                  color: scheme.primary,
                ),
              ),
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: scheme.onSurface),
                onPressed:
                    viewModel.isLoading
                        ? null
                        : () {
                          HapticFeedback.heavyImpact();
                          context.go("/");
                        },
              ),
            ),
            body: SafeArea(
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (_selectedImage == null)
                              GestureDetector(
                                onTap: () => {_pickImage(context)},
                                child: Container(
                                  width: double.infinity,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: scheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/upload-icon.png',
                                        height: 50,
                                        width: 50,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        "Upload a photo",
                                        style: FontStyles.bodyMediumLight
                                            .copyWith(
                                              fontSize: 14,
                                              color: scheme.onSurface
                                                  .withValues(alpha: 0.6),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (_selectedImage == null) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Face clearly visible, good light. Couples and groups are welcome.',
                                textAlign: TextAlign.center,
                                style: FontStyles.bodyMediumLight,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "We don't store your photos.",
                                textAlign: TextAlign.center,
                                style: FontStyles.bodyMediumLight,
                              ),
                            ],
                            if (_selectedImage != null)
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      File(_selectedImage!.path),
                                      fit: BoxFit.contain,
                                      width: double.infinity,
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: GestureDetector(
                                      onTap: _removeImage,
                                      child: const CircleAvatar(
                                        radius: 20,
                                        backgroundColor: Colors.black54,
                                        child: Icon(
                                          Icons.close,
                                          size: 24,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 20),
                            const SizedBox(height: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '- AI results may vary in accuracy.',
                                  style: FontStyles.bodyMediumLight.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '- Safety filters may block generations. Retry if this seems incorrect.',
                                  style: FontStyles.bodyMediumLight.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '- You retain commercial rights to your images.',
                                  style: FontStyles.bodyMediumLight.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 75,
                        child: ElevatedButton(
                          onPressed:
                              viewModel.isLoading
                                  ? null
                                  : () {
                                    HapticFeedback.heavyImpact();

                                    final prompt =
                                        viewModel.selectedStyle?.prompt ?? '';

                                    if (prompt.isEmpty) return;

                                    final image = _selectedImage;
                                    if (image == null) {
                                      showSnackBar(
                                        context,
                                        'Please upload a photo first',
                                      );
                                      return;
                                    }

                                    _submit(prompt, File(image.path));
                                  },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          child:
                              viewModel.isLoading
                                  ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: scheme.onPrimary,
                                          strokeWidth: 3,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        _loadingMessage(context),
                                        style: FontStyles.bodyMediumLight
                                            .copyWith(fontSize: 18),
                                      ),
                                    ],
                                  )
                                  : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/generate-icon.png',
                                        height: 32,
                                        width: 32,
                                        color: scheme.onPrimary,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Generate',
                                        style: FontStyles.bodyLargeLight,
                                      ),
                                    ],
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            resizeToAvoidBottomInset: true,
          ),
        );
      },
    );
  }

  String _loadingMessage(BuildContext context) {
    final provider = context.read<ThemeProvider>();
    final messages = (viewModel.theme ?? provider.activeTheme).loadingMessages;
    return messages[_loadingMessageIndex % messages.length];
  }
}
