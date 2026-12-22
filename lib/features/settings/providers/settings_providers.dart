import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_service.dart';

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(),
);

class SettingsState {
  final String currencyCode;
  final String currencySymbol;
  final ThemeMode themeMode;

  const SettingsState({
    this.currencyCode = 'NGN',
    this.currencySymbol = '₦',
    this.themeMode = ThemeMode.system,
  });
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<SettingsState> {
  @override
  Future<SettingsState> build() async {
    final service = ref.watch(settingsServiceProvider);
    final code = await service.getCurrencyCode();
    final symbol = await service.getCurrencySymbol();
    final themeMode = await service.getThemeMode();
    return SettingsState(
      currencyCode: code,
      currencySymbol: symbol,
      themeMode: themeMode,
    );
  }

  Future<void> updateCurrency(String code, String symbol) async {
    final service = ref.read(settingsServiceProvider);
    await service.setCurrency(code, symbol);
    final current = state.value ?? const SettingsState();
    state = AsyncData(
      SettingsState(
        currencyCode: code,
        currencySymbol: symbol,
        themeMode: current.themeMode,
      ),
    );
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final service = ref.read(settingsServiceProvider);
    await service.setThemeMode(mode);
    final current = state.value ?? const SettingsState();
    state = AsyncData(
      SettingsState(
        currencyCode: current.currencyCode,
        currencySymbol: current.currencySymbol,
        themeMode: mode,
      ),
    );
  }
}
