import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

/// 화면 모드 (시스템/라이트/다크). 기기에 저장해 다음 실행에도 유지한다.
class ThemeModeViewModel extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';
  static const _storage = FlutterSecureStorage();

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    try {
      final v = await _storage.read(key: _key);
      final mode = ThemeMode.values.where((m) => m.name == v).firstOrNull;
      if (mode != null && ref.mounted) state = mode;
    } catch (_) {}
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    try {
      await _storage.write(key: _key, value: mode.name);
    } catch (_) {}
  }
}

final themeModeProvider = NotifierProvider<ThemeModeViewModel, ThemeMode>(
  ThemeModeViewModel.new,
);
