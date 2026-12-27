import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:portfolio/core/storage/local_storage.dart';

/// Manages Dark / Light mode with synchronous hydration from [LocalStorage]
/// so light-theme visits never flash dark on startup.
class ThemeCubit extends Cubit<bool> {
  ThemeCubit(this._storage) : super(_storage.isDarkMode());

  final LocalStorage _storage;

  Future<void> toggleTheme() => setDarkMode(!state);

  Future<void> setDarkMode(bool isDark) async {
    if (isClosed || state == isDark) return;
    emit(isDark);
    await _storage.setDarkMode(isDark);
  }
}
