import 'dart:convert';

import 'package:aiphotokit/data/image_service.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:aiphotokit/ui/home/view_model/home_viewmodel.dart';
import 'package:aiphotokit/ui/home/widgets/preview_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, dynamic> data;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    data =
        jsonDecode(await rootBundle.loadString('assets/data.json'))
            as Map<String, dynamic>;
  });

  testWidgets('a saved result offers sharing, saving and its original style', (
    tester,
  ) async {
    final themes = ThemeProvider.fromJson(data);
    final theme = themes.themes.firstWhere(
      (item) => item.id == 'valentines-day',
    );
    final style = theme.styles.first;
    final viewModel = HomeViewModel(imageService: ImageService());
    Object? selected;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder:
              (_, state) => PreviewWidget(
                viewModel: viewModel,
                image: GeneratedImage(
                  url: 'https://example.test/a.png',
                  themeId: theme.id,
                  styleId: style.id,
                ),
              ),
        ),
        GoRoute(
          path: '/compose',
          builder: (_, state) {
            selected = state.extra;
            return const Scaffold(body: Text('Upload'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(themes.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themes,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Generate'), findsNothing);
    await tester.pumpAndSettle();
    expect(selected, style);
    expect(themes.activeTheme, theme);
    expect(find.text('Upload'), findsOneWidget);
  });

  testWidgets('legacy results do not offer a same-style action', (
    tester,
  ) async {
    final themes = ThemeProvider.fromJson(data);
    addTearDown(themes.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themes,
        child: MaterialApp(
          home: PreviewWidget(
            viewModel: HomeViewModel(imageService: ImageService()),
            image: const GeneratedImage(url: 'https://example.test/old.png'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Generate'), findsNothing);
  });
}
