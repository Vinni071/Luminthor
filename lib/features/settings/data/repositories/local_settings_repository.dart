import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/core/storage/key_value_store.dart';
import 'package:luminthor/features/settings/domain/entities/app_settings.dart';
import 'package:luminthor/features/settings/domain/repositories/settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  // Storage keys are part of the persisted format; do not rename.
  static const fontSizeKey = 'editor_font_size';
  static const lightThemeKey = 'editor_light_theme';
  static const systemThemeKey = 'editor_system_theme';

  final KeyValueStore _store;

  const LocalSettingsRepository(this._store);

  @override
  AppSettings load() {
    final fontSize = _store.read(fontSizeKey);
    return AppSettings(
      fontSize: fontSize is num
          ? AppSettings.normalizeFontSize(fontSize.toDouble())
          : AppSettings.defaultFontSize,
      useLightTheme: _store.read(lightThemeKey) == true,
      followSystemTheme: _store.read(systemThemeKey) == true,
    );
  }

  @override
  Future<void> saveFontSize(double fontSize) =>
      _store.write(fontSizeKey, fontSize);

  @override
  Future<void> saveTheme(
      {required bool useLightTheme, required bool followSystemTheme}) async {
    await _store.write(lightThemeKey, useLightTheme);
    await _store.write(systemThemeKey, followSystemTheme);
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(keyValueStoreProvider)),
);
