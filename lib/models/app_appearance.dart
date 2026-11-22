import 'package:flutter/material.dart';

class AppAppearance {
  const AppAppearance({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'es',
  });

  final ThemeMode themeMode;
  final String languageCode;

  AppAppearance copyWith({ThemeMode? themeMode, String? languageCode}) =>
      AppAppearance(
        themeMode: themeMode ?? this.themeMode,
        languageCode: languageCode ?? this.languageCode,
      );

  Map<String, String> toJson() => {
    'themeMode': themeMode.name,
    'languageCode': languageCode,
  };

  factory AppAppearance.fromJson(Map<String, dynamic> json) {
    final name = json['themeMode'] as String?;
    final mode = ThemeMode.values.where((item) => item.name == name);
    return AppAppearance(
      themeMode: mode.isEmpty ? ThemeMode.system : mode.first,
      languageCode: json['languageCode'] == 'en' ? 'en' : 'es',
    );
  }
}
