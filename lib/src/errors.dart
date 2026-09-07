/// Error codes for push and store-update failures.
enum PluginErrorCode {
  /// The current platform is not Android or iOS.
  unsupportedPlatform,

  /// No Activity is attached to the plugin.
  noActivity,

  /// Notification permission was not granted.
  permissionDenied,

  /// A token could not be obtained.
  tokenUnavailable,

  /// Native call timed out.
  timeout,

  /// A store/push call is already in flight.
  alreadyInProgress,

  /// The compiled provider cannot serve the call.
  providerMismatch,

  /// Native plugin returned a failure.
  nativeFailure,

  /// A version string could not be parsed.
  invalidVersion,
}

/// Typed failure from push or store-update APIs.
final class PluginException implements Exception {
  /// Creates a typed plugin exception.
  const PluginException({required this.code, required this.message});

  /// Machine-readable code.
  final PluginErrorCode code;

  /// Human-readable message. Must not contain tokens.
  final String message;

  /// Maps a native error code string to [PluginErrorCode].
  static PluginErrorCode codeFromName(String name) {
    return switch (name) {
      'noActivity' => PluginErrorCode.noActivity,
      'permissionDenied' => PluginErrorCode.permissionDenied,
      'tokenUnavailable' => PluginErrorCode.tokenUnavailable,
      'timeout' => PluginErrorCode.timeout,
      'alreadyInProgress' => PluginErrorCode.alreadyInProgress,
      'providerMismatch' => PluginErrorCode.providerMismatch,
      'invalidVersion' => PluginErrorCode.invalidVersion,
      'unsupportedPlatform' => PluginErrorCode.unsupportedPlatform,
      _ => PluginErrorCode.nativeFailure,
    };
  }

  @override
  String toString() => 'PluginException($code): $message';
}

/// Push-specific exception.
final class PushException extends PluginException {
  /// Creates a push exception.
  const PushException({required super.code, required super.message});
}

/// Store-update-specific exception.
final class StoreUpdateException extends PluginException {
  /// Creates a store-update exception.
  const StoreUpdateException({required super.code, required super.message});
}
