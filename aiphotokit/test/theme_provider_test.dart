import 'dart:convert';

import 'package:aiphotokit/data/theme_model.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:aiphotokit/ui/home/widgets/theme_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, dynamic> data;

  setUp(() async {
    data =
        jsonDecode(await rootBundle.loadString('assets/data.json'))
            as Map<String, dynamic>;
    data['activeTheme'] = null;
  });

  test('loads configured names, cards and active seasonal theme', () {
    final provider = ThemeProvider.fromJson(data, today: DateTime(2026, 2, 14));
    expect(provider.activeTheme.id, 'valentines-day');
    expect(provider.activeTheme.name, "Valentine's day");
    expect(provider.activeTheme.styles.first.prompt, isNotEmpty);
    expect(provider.activeTheme.loadingMessages.first, 'Creating magic...');
    expect(
      provider.themeData.extension<AppColors>()!.card,
      provider.defaultPalette.card,
    );
  });

  test('theme colors are isolated from the default app palette', () {
    final provider = ThemeProvider.fromJson(data, today: DateTime(2026, 2, 14));
    final theme = provider.themes.firstWhere(
      (theme) => theme.id == 'valentines-day',
    );
    expect(
      provider.themeData.colorScheme.primary,
      provider.defaultPalette.primary,
    );
    expect(
      provider.themeDataFor(theme).colorScheme.primary,
      theme.palette.primary,
    );
    expect(
      provider.themeData.colorScheme.primary,
      provider.defaultPalette.primary,
    );
  });

  test('configured override wins over automatic season', () {
    data['activeTheme'] = 'birthday';
    final provider = ThemeProvider.fromJson(data, today: DateTime(2026, 2, 14));
    expect(provider.seasonalThemes.first.id, 'birthday');
    expect(provider.activeTheme.id, 'birthday');
    expect(
      provider.evergreenThemes.any((theme) => theme.id == 'birthday'),
      isFalse,
    );
  });

  test('season dates include both ends and support crossing years', () {
    final raw = (data['themes'] as List).first as Map<String, dynamic>;
    raw['season'] = 'seasonal';
    raw['startDate'] = '12-15';
    raw['endDate'] = '01-10';
    final theme = ThemeModel.fromJson(raw);
    expect(theme.isActiveOn(DateTime(2026, 12, 15)), isTrue);
    expect(theme.isActiveOn(DateTime(2027, 1, 10)), isTrue);
    expect(theme.isActiveOn(DateTime(2027, 1, 11)), isFalse);
    raw['startDate'] = '02-30';
    expect(() => ThemeModel.fromJson(raw), throwsFormatException);
  });

  test('rejects an unknown override', () {
    data['activeTheme'] = 'missing';
    expect(() => ThemeProvider.fromJson(data), throwsFormatException);
  });

  test('reports a missing default palette with rebuild guidance', () {
    data.remove('defaultPalette');
    expect(
      () => ThemeProvider.fromJson(data),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(contains('defaultPalette'), contains('Rebuild')),
        ),
      ),
    );
  });

  testWidgets('a home card selects its theme and passes its style to compose', (
    tester,
  ) async {
    const channel = MethodChannel('purchases_flutter');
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
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    final provider = ThemeProvider.fromJson(data, today: DateTime(2026, 2, 14));
    Object? selected;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ThemeHomeScreen(),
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
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp.router(
          routerConfig: router,
          theme: provider.themeData,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Results'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Hearts in the background'));
    await tester.pumpAndSettle();
    expect(find.text('Upload'), findsOneWidget);
    expect(selected, provider.activeTheme.styles.first);
    expect(provider.activeTheme.id, 'valentines-day');
  });
}
