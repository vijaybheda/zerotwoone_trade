import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/storage/storage_failure.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// A document read from disk, and whether the primary copy had to be
/// replaced by its backup.
class StoredDocument {
  const StoredDocument(this.payload, {required this.restoredFromBackup});

  final Map<String, Object?> payload;
  final bool restoredFromBackup;
}

/// Small JSON documents persisted crash-safely in the app support directory.
///
/// * Each file is an envelope `{schemaVersion, checksum, payload}`; the
///   SHA-256 checksum detects truncated or tampered files.
/// * Writes go to `name.tmp`, are flushed, then renamed over the target, so a
///   crash mid-write never leaves a half-written document.
/// * The previous good copy is kept as `name.bak` and used when the primary
///   fails verification.
/// * Writes to the same document are serialised in call order.
class DocumentStore {
  DocumentStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  final Future<Directory> Function() _directory;
  final Map<String, Future<void>> _writeQueues = {};

  static Future<Directory> _defaultDirectory() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}/documents');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// Returns `null` if the document has never been written.
  ///
  /// Throws [StorageFailure] if neither the primary nor the backup verifies.
  Future<StoredDocument?> read(String name) async {
    await _settled(name);
    final dir = await _directory();
    final primary = File('${dir.path}/$name');
    final backup = File('${dir.path}/$name.bak');
    if (!primary.existsSync() && !backup.existsSync()) return null;
    StorageFailure? primaryFailure;
    if (primary.existsSync()) {
      try {
        final payload = _decode(await primary.readAsString());
        return StoredDocument(payload, restoredFromBackup: false);
      } on StorageFailure catch (failure) {
        primaryFailure = failure;
      }
    }
    if (backup.existsSync()) {
      final payload = _decode(await backup.readAsString());
      return StoredDocument(payload, restoredFromBackup: true);
    }
    throw primaryFailure!;
  }

  /// Queues a write; the returned future completes when this write is on disk.
  Future<void> write(String name, Map<String, Object?> payload) {
    final next = _settled(name).then((_) => _write(name, payload));
    _writeQueues[name] = next;
    return next;
  }

  /// Overwrites the primary file with garbage so the backup recovery path can
  /// be demonstrated. Debug builds only.
  Future<void> debugCorrupt(String name) async {
    if (!kDebugMode) return;
    await _settled(name);
    final dir = await _directory();
    await File('${dir.path}/$name').writeAsString('{"corrupt', flush: true);
  }

  Future<void> _settled(String name) async {
    try {
      await _writeQueues[name];
    } on Object {
      // A failed earlier write must not block later reads or writes; the
      // caller of that write already received the error.
    }
  }

  Future<void> _write(String name, Map<String, Object?> payload) async {
    try {
      final dir = await _directory();
      final target = File('${dir.path}/$name');
      final temp = File('${dir.path}/$name.tmp');
      final canonical = jsonEncode(payload);
      final envelope = jsonEncode({
        'schemaVersion': AppConfig.documentSchemaVersion,
        'checksum': _checksum(canonical),
        'payload': payload,
      });
      if (target.existsSync()) {
        try {
          _decode(await target.readAsString());
          await target.copy('${dir.path}/$name.bak');
        } on StorageFailure {
          // Never replace a good backup with a corrupt primary.
        }
      }
      await temp.writeAsString(envelope, flush: true);
      await temp.rename(target.path);
    } on FileSystemException catch (error) {
      throw StorageFailure(StorageFailureType.writeFailed, error);
    }
  }

  Map<String, Object?> _decode(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error) {
      throw StorageFailure(StorageFailureType.corrupted, error);
    }
    if (decoded is! Map<String, Object?>) {
      throw const StorageFailure(StorageFailureType.corrupted);
    }
    final version = decoded['schemaVersion'];
    final checksum = decoded['checksum'];
    final payload = decoded['payload'];
    if (version != AppConfig.documentSchemaVersion) {
      throw StorageFailure(StorageFailureType.unsupportedVersion, version);
    }
    if (checksum is! String || payload is! Map<String, Object?>) {
      throw const StorageFailure(StorageFailureType.corrupted);
    }
    if (_checksum(jsonEncode(payload)) != checksum) {
      throw const StorageFailure(StorageFailureType.corrupted);
    }
    return payload;
  }

  static String _checksum(String canonical) =>
      sha256.convert(utf8.encode(canonical)).toString();
}
