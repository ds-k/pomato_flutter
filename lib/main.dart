import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'design/design.dart';
import 'ui/pages/splash/splash_page.dart';
import 'ui/providers/providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(const ProviderScope(child: PomatoApp()));
}

class PomatoApp extends StatelessWidget {
  const PomatoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '포마토',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildPomatoTheme(),
      builder: (context, child) => MediaQuery(
        // 시스템 글꼴 크기는 반영하되 레이아웃이 깨지지 않도록 상한
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.of(context).textScaler.clamp(maxScaleFactor: 1.3),
        ),
        child: child!,
      ),
      home: const SplashPage(),
    );
  }
}
