enum StorageFailureType { corrupted, unsupportedVersion, writeFailed }

class StorageFailure implements Exception {
  const StorageFailure(this.type, [this.cause]);

  final StorageFailureType type;
  final Object? cause;

  @override
  String toString() => 'StorageFailure(${type.name}, $cause)';
}
