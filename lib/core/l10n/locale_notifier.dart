import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocaleNotifier extends ChangeNotifier {
  LocaleNotifier([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'qlic_language';
  final FlutterSecureStorage _storage;
  Locale? _locale;

  Locale? get locale => _locale;

  String get apiLanguage {
    final code =
        _locale?.languageCode ?? PlatformDispatcher.instance.locale.languageCode;
    return code == 'es' ? 'es-419' : 'en';
  }

  Future<void> load() async {
    final code = await _storage.read(key: _key);
    if (code != null && (code == 'en' || code == 'es')) _locale = Locale(code);
    notifyListeners();
  }

  Future<void> setLanguage(String? code) async {
    _locale = code == null ? null : Locale(code);
    if (code == null) {
      await _storage.delete(key: _key);
    } else {
      await _storage.write(key: _key, value: code);
    }
    notifyListeners();
  }
}