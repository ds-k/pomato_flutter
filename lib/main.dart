import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'design/design.dart';
import 'ui/pages/splash/splash_page.dart';
import 'ui/providers/providers.dart';
import 'ui/viewmodels/theme_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 콘텐츠가 상태바/홈 인디케이터 아래까지 그려지는 edge-to-edge
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  // API 실패는 화면에서 '다시 시도'로 처리하므로 자동 재시도는 끈다
  runApp(ProviderScope(retry: (_, _) => null, child: const PomatoApp()));
}

class PomatoApp extends ConsumerWidget {
  const PomatoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: '포마토',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildPomatoTheme(Brightness.light),
      darkTheme: buildPomatoTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.of(context).textScaler
              .clamp(maxScaleFactor: 1.3),
        ),
        child: child!,
      ),
      home: const SplashPage(),
    );
  }
}
