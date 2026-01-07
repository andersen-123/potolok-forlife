import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class CompanyProfile {
  final String name;
  final String phone;
  final String address;

  const CompanyProfile({
    required this.name,
    required this.phone,
    required this.address,
  });

  CompanyProfile copyWith({
    String? name,
    String? phone,
    String? address,
  }) {
    return CompanyProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}

@immutable
class AppSettingsState {
  final bool isLoaded;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final String languageCode;
  final CompanyProfile companyProfile;

  const AppSettingsState({
    required this.isLoaded,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.languageCode,
    required this.companyProfile,
  });

  factory AppSettingsState.initial() {
    return const AppSettingsState(
      isLoaded: false,
      themeMode: ThemeMode.system,
      notificationsEnabled: false,
      languageCode: 'ru',
      companyProfile: CompanyProfile(name: '', phone: '', address: ''),
    );
  }

  AppSettingsState copyWith({
    bool? isLoaded,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    String? languageCode,
    CompanyProfile? companyProfile,
  }) {
    return AppSettingsState(
      isLoaded: isLoaded ?? this.isLoaded,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      languageCode: languageCode ?? this.languageCode,
      companyProfile: companyProfile ?? this.companyProfile,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsState> {
  static const _kThemeMode = 'settings.theme_mode';
  static const _kNotificationsEnabled = 'settings.notifications_enabled';
  static const _kLanguageCode = 'settings.language_code';
  static const _kCompanyName = 'settings.company.name';
  static const _kCompanyPhone = 'settings.company.phone';
  static const _kCompanyAddress = 'settings.company.address';

  SharedPreferences? _prefs;

  AppSettingsNotifier() : super(AppSettingsState.initial()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;

    final themeMode = _decodeThemeMode(prefs.getString(_kThemeMode));
    final notificationsEnabled = prefs.getBool(_kNotificationsEnabled) ?? false;
    final languageCode = prefs.getString(_kLanguageCode) ?? 'ru';

    final companyProfile = CompanyProfile(
      name: prefs.getString(_kCompanyName) ?? '',
      phone: prefs.getString(_kCompanyPhone) ?? '',
      address: prefs.getString(_kCompanyAddress) ?? '',
    );

    state = state.copyWith(
      isLoaded: true,
      themeMode: themeMode,
      notificationsEnabled: notificationsEnabled,
      languageCode: languageCode,
      companyProfile: companyProfile,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs?.setString(_kThemeMode, _encodeThemeMode(mode));
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _prefs?.setBool(_kNotificationsEnabled, enabled);
  }

  Future<void> setLanguageCode(String code) async {
    state = state.copyWith(languageCode: code);
    await _prefs?.setString(_kLanguageCode, code);
  }

  Future<void> setCompanyProfile(CompanyProfile profile) async {
    state = state.copyWith(companyProfile: profile);
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_kCompanyName, profile.name);
    await prefs.setString(_kCompanyPhone, profile.phone);
    await prefs.setString(_kCompanyAddress, profile.address);
  }

  Future<void> resetToDefaults() async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.remove(_kThemeMode);
      await prefs.remove(_kNotificationsEnabled);
      await prefs.remove(_kLanguageCode);
      await prefs.remove(_kCompanyName);
      await prefs.remove(_kCompanyPhone);
      await prefs.remove(_kCompanyAddress);
    }

    state = AppSettingsState.initial().copyWith(isLoaded: true);
  }

  static ThemeMode _decodeThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String _encodeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettingsState>(
  (ref) => AppSettingsNotifier(),
);
