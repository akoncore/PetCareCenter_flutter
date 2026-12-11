import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CachedEntry {
  const CachedEntry(this.data, this.savedAt);
  final Object? data;
  final DateTime savedAt;
}

/// Offline storage for the public catalogue (clinics and services).
abstract class CatalogueCache {
  Future<void> write(String key, Object? data);
  Future<CachedEntry?> read(String key);
  Future<void> clear();
}

/// Stores JSON files in the application documents directory.
class FileCatalogueCache implements CatalogueCache {
  FileCatalogueCache({Future<Directory> Function()? directory})
      : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file(String key) async {
    final base = await _directory();
    final dir = Directory('${base.path}${Platform.pathSeparator}catalogue_cache');
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}${Platform.pathSeparator}$key.json');
  }

  @override
  Future<void> write(String key, Object? data) async {
    final file = await _file(key);
    await file.writeAsString(jsonEncode({
      'saved_at': DateTime.now().toIso8601String(),
      'data': data,
    }));
  }

  @override
  Future<CachedEntry?> read(String key) async {
    try {
      final file = await _file(key);
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return CachedEntry(json['data'], DateTime.parse(json['saved_at'] as String));
    } catch (_) {
      return null; // A corrupt cache must never crash the app.
    }
  }

  @override
  Future<void> clear() async {
    final base = await _directory();
    final dir = Directory('${base.path}${Platform.pathSeparator}catalogue_cache');
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}

class MemoryCatalogueCache implements CatalogueCache {
  final Map<String, CachedEntry> _entries = {};

  @override
  Future<void> write(String key, Object? data) async {
    // Round-trip through JSON so the behaviour matches the file cache.
    _entries[key] = CachedEntry(jsonDecode(jsonEncode(data)), DateTime(2026, 1, 1));
  }

  @override
  Future<CachedEntry?> read(String key) async => _entries[key];

  @override
  Future<void> clear() async => _entries.clear();
}
