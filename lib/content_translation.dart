import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

final contentTranslation = ContentTranslation();

final _chinese = RegExp(r'[\u4e00-\u9fff]');

class ContentTranslation {
  final active = ValueNotifier(false);
  final downloading = ValueNotifier(false);
  final _cache = <String, String>{};
  final _pending = <String, Future<String?>>{};
  final _models = OnDeviceTranslatorModelManager();
  OnDeviceTranslator? _translator;

  static const _cacheLimit = 600;

  static bool get supported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  String? cached(String text) => _cache[text.trim()];

  Future<bool> prepare() async {
    if (!supported) return false;
    downloading.value = true;
    try {
      for (final language in [
        TranslateLanguage.chinese,
        TranslateLanguage.english,
      ]) {
        if (await _models.isModelDownloaded(language.bcpCode)) continue;
        if (!await _models.downloadModel(
          language.bcpCode,
          isWifiRequired: false,
        )) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      downloading.value = false;
    }
  }

  Future<String?> translate(String text) {
    final source = text.trim();
    if (!active.value || !_chinese.hasMatch(source)) {
      return Future.value(null);
    }
    if (_cache[source] case final hit?) return Future.value(hit);
    return _pending[source] ??= _run(
      source,
    ).whenComplete(() => _pending.remove(source));
  }

  Future<String?> _run(String source) async {
    try {
      final translator = _translator ??= OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.chinese,
        targetLanguage: TranslateLanguage.english,
      );
      final result = (await translator.translateText(source)).trim();
      if (result.isEmpty || result == source) return null;
      _cache[source] = result;
      if (_cache.length > _cacheLimit) _cache.remove(_cache.keys.first);
      return result;
    } catch (_) {
      return null;
    }
  }
}
