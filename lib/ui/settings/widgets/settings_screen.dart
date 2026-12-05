import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:aiphotokit/ui/core/fonts.dart';
import 'package:aiphotokit/ui/core/snackbar.dart';
import 'package:aiphotokit/ui/settings/view_models/settings_viewmodel.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final SettingsViewmodel viewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsViewmodel get viewModel => widget.viewModel;

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        showSnackBar(context, 'Could not launch $url');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () {
            HapticFeedback.heavyImpact();
            context.go("/");
          },
        ),
        forceMaterialTransparency: true,
        title: Text('Settings', style: FontStyles.titleMediumLight),
      ),
      body: ListView(
        children: [
          ListTile(
            title: Text('Restore Purchases', style: FontStyles.bodyMediumLight),
            trailing: const Icon(CupertinoIcons.arrow_counterclockwise),
            onTap: () async {
              try {
                await Purchases.restorePurchases();
                if (context.mounted) {
                  showSnackBar(context, 'Purchases restored');
                }
              } on PlatformException catch (error) {
                if (context.mounted) {
                  showSnackBar(
                    context,
                    'Could not restore purchases: ${error.message ?? error.code}',
                  );
                }
              }
            },
          ),
          ListTile(
            title: Text('Terms of Service', style: FontStyles.bodyMediumLight),
            trailing: const Icon(CupertinoIcons.chevron_forward),
            onTap: () {
              HapticFeedback.mediumImpact();
              _launchURL('https://saifrashed.com/terms-and-privacy.pdf');
            },
          ),
          ListTile(
            title: Text('Privacy Policy', style: FontStyles.bodyMediumLight),
            trailing: const Icon(CupertinoIcons.chevron_forward),
            onTap: () {
              HapticFeedback.mediumImpact();
              _launchURL('https://saifrashed.com/terms-and-privacy.pdf');
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            child: Center(
              child: Text(
                'AIKit 1.0.0',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
