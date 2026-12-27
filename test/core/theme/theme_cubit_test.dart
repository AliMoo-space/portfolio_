import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/constants/storage_keys.dart';
import 'package:portfolio/core/design_system/theme/theme_cubit.dart';
import 'package:portfolio/core/storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    test('defaults to dark mode synchronously when no preference is stored',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(LocalStorage(prefs));

      expect(cubit.state, isTrue);
      await cubit.close();
    });

    test('hydrates saved light mode synchronously without initial dark flash',
        () async {
      SharedPreferences.setMockInitialValues({StorageKeys.isDarkMode: false});
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(LocalStorage(prefs));

      expect(cubit.state, isFalse);
      await cubit.close();
    });

    test('toggleTheme flips state and persists to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({StorageKeys.isDarkMode: true});
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(LocalStorage(prefs));

      await cubit.toggleTheme();
      expect(cubit.state, isFalse);
      expect(prefs.getBool(StorageKeys.isDarkMode), isFalse);

      await cubit.toggleTheme();
      expect(cubit.state, isTrue);
      expect(prefs.getBool(StorageKeys.isDarkMode), isTrue);
      await cubit.close();
    });
  });
}
