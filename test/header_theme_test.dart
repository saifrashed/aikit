import 'dart:convert';

import 'package:flutter/cupertino.dart';

import 'package:aiphotokit/data/image_service.dart';
import 'package:aiphotokit/main.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:aiphotokit/ui/compose/widgets/compose_screen.dart';
import 'package:aiphotokit/ui/core/credit_balance_button.dart';
import 'package:aiphotokit/ui/core/home_header.dart';
import 'package:aiphotokit/ui/home/widgets/home_screen.dart';
import 'package:aiphotokit/ui/home/widgets/preview_widget.dart';
import 'package:aiphotokit/ui/home/widgets/theme_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ThemeProvider themes;
  const channel = MethodChannel('purchases_flutter');

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'image_urls': ['https://example.test/result.png'],
    });
    final json =
        jsonDecode(await rootBundle.loadString('assets/data.json'))
            as Map<String, dynamic>;
    json['activeTheme'] = 'valentines-day';
    themes = ThemeProvider.fromJson(json);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getVirtualCurrencies') {
            return {
              'all': {
                'CRD': {'balance': 3, 'name': 'Credits', 'code': 'CRD'},
              },
            };
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    themes.dispose();
  });

  testWidgets('themes apply only during creation and both headers match', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider(create: (_) => ImageService()),
          ChangeNotifierProvider.value(value: themes),
        ],
        child: const MainApp(),
      ),
    );
    await tester.pumpAndSettle();

    void expectHeader(String toggle) {
      expect(find.byType(HomeHeader), findsOneWidget);
      expect(find.image(const AssetImage('assets/logo.png')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text(toggle), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.gear), findsOneWidget);
      final logo = tester.getRect(
        find.image(const AssetImage('assets/logo.png')),
      );
      final credit = tester.getRect(find.byType(CreditBalanceButton));
      final toggleRect = tester.getRect(find.text(toggle));
      expect(logo.left, lessThan(credit.left));
      expect(toggleRect.right, lessThanOrEqualTo(credit.left));
      final creditButton = tester.widget<TextButton>(
        find.descendant(
          of: find.byType(CreditBalanceButton),
          matching: find.byType(TextButton),
        ),
      );
      final toggleButton = tester.widget<TextButton>(
        find.ancestor(
          of: find.text(toggle),
          matching: find.bySubtype<TextButton>(),
        ),
      );
      expect(
        creditButton.style!.foregroundColor!.resolve({}),
        themes.defaultPalette.text,
      );
      expect(
        toggleButton.style!.foregroundColor!.resolve({}),
        themes.defaultPalette.text,
      );
    }

    expectHeader('Results');
    final homeContext = tester.element(find.byType(ThemeHomeScreen));
    expect(
      Theme.of(homeContext).colorScheme.primary,
      themes.defaultPalette.primary,
    );
    await tester.tap(find.text('Hearts background'));
    await tester.pumpAndSettle();
    final composeContext = tester.element(find.byType(ComposeScreen));
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Hearts background'),
      ),
      findsOneWidget,
    );
    expect(themes.defaultPalette.primary, const Color(0xFFFFD60A));
    final valentine = themes.themes.firstWhere(
      (theme) => theme.id == 'valentines-day',
    );
    expect(
      Theme.of(composeContext).colorScheme.primary,
      valentine.palette.primary,
    );

    GoRouter.of(composeContext).go('/gallery');
    await tester.pumpAndSettle();
    expectHeader('Home');
    final resultsContext = tester.element(find.byType(HomeScreen));
    expect(
      Theme.of(resultsContext).colorScheme.primary,
      themes.defaultPalette.primary,
    );
    await tester.tap(find.byIcon(CupertinoIcons.exclamationmark_triangle));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(PreviewWidget))).colorScheme.primary,
      themes.defaultPalette.primary,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expectHeader('Results');
    expect(
      Theme.of(
        tester.element(find.byType(ThemeHomeScreen)),
      ).colorScheme.primary,
      themes.defaultPalette.primary,
    );
    await tester.tap(find.text('Hearts background'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.back));
    await tester.pumpAndSettle();
    expectHeader('Results');
    expect(
      Theme.of(
        tester.element(find.byType(ThemeHomeScreen)),
      ).colorScheme.primary,
      themes.defaultPalette.primary,
    );
  });
}
