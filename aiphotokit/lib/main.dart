import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:aiphotokit/config/dependencies.dart';
import 'package:aiphotokit/config/router.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:provider/provider.dart';

Future<void> initRevenueCat() async {
  // ignore: deprecated_member_use
  await Purchases.setDebugLogsEnabled(true);

  PurchasesConfiguration configuration = PurchasesConfiguration("");

  if (Platform.isIOS) {
    configuration = PurchasesConfiguration(dotenv.env['REVENUECAT_IOS'] ?? '');
  }

  await Purchases.configure(configuration);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  await initRevenueCat();
  final themeProvider = await ThemeProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ...defaultProviders,
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final GoRouter _router = router();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AIPhotoKit',
      theme: context.read<ThemeProvider>().themeData,
      routerConfig: _router,
    );
  }
}
