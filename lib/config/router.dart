import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aiphotokit/ui/compose/view_model/compose_viewmodel.dart';
import 'package:aiphotokit/ui/compose/widgets/compose_screen.dart';
import 'package:aiphotokit/ui/home/view_model/home_viewmodel.dart';
import 'package:aiphotokit/ui/home/widgets/home_screen.dart';
import 'package:aiphotokit/ui/settings/view_models/settings_viewmodel.dart';
import 'package:aiphotokit/ui/settings/widgets/settings_screen.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:aiphotokit/data/style_model.dart';
import 'package:aiphotokit/ui/home/widgets/theme_home_screen.dart';
import 'package:aiphotokit/ui/home/widgets/style_preview_widget.dart';
import 'package:provider/provider.dart';

GoRouter router() => GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/',
      pageBuilder:
          (context, state) => NoTransitionPage(child: const ThemeHomeScreen()),
    ),
    GoRoute(
      path: '/gallery',
      pageBuilder:
          (context, state) => NoTransitionPage(
            child: HomeScreen(
              viewModel: HomeViewModel(imageService: context.read()),
            ),
          ),
    ),
    GoRoute(
      path: '/style-preview',
      pageBuilder: (context, state) {
        final provider = context.read<ThemeProvider>();
        final extra = state.extra as Map<String, dynamic>?;
        final style = extra?['style'] as StyleModel?;
        final themeId = extra?['themeId'] as String?;

        if (style == null || themeId == null) {
          return NoTransitionPage(
            child: Scaffold(
              body: Center(
                child: Text('Invalid preview state'),
              ),
            ),
          );
        }

        final theme =
            provider.themes
                .where((item) => item.id == themeId)
                .firstOrNull;

        return NoTransitionPage(
          child: Theme(
            data:
                theme == null
                    ? provider.themeData
                    : provider.themeDataFor(theme),
            child: StylePreviewWidget(
              style: style,
              themeId: themeId,
            ),
          ),
        );
      },
    ),
    GoRoute(
      path: '/compose',
      pageBuilder: (context, state) {
        final provider = context.read<ThemeProvider>();
        final style = state.extra as StyleModel?;
        final theme =
            provider.themes
                .where((item) => item.styles.contains(style))
                .firstOrNull;
        return NoTransitionPage(
          child: Theme(
            data:
                theme == null
                    ? provider.themeData
                    : provider.themeDataFor(theme),
            child: ComposeScreen(
              viewModel: ComposeViewmodel(
                imageService: context.read(),
                initialStyle: style,
                theme: theme,
              ),
            ),
          ),
        );
      },
    ),
    GoRoute(
      path: '/settings',
      pageBuilder:
          (context, state) => NoTransitionPage(
            child: SettingsScreen(viewModel: SettingsViewmodel()),
          ),
    ),
  ],
);
