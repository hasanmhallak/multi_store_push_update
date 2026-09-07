import 'package:version/version.dart';

/// Compile-time push / store provider.
enum PushProvider {
  /// Firebase Cloud Messaging and Play Store lookup.
  fcm,

  /// HMS Push Kit and AppGallery update lookup.
  hms,
}

/// Token bound to a specific [PushProvider] so backends cannot mix FCM and HMS.
final class PushToken {
  /// Creates a provider-tagged token.
  const PushToken({required this.provider, required this.value});

  /// Provider that issued [value].
  final PushProvider provider;

  /// Opaque registration token. Never log this value.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushToken && provider == other.provider && value == other.value;

  @override
  int get hashCode => Object.hash(provider, value);
}

/// Normalized notification permission.
enum PushPermissionStatus {
  /// Notifications are allowed.
  granted,

  /// Notifications are denied.
  denied,

  /// The user has not been asked.
  notDetermined,

  /// iOS provisional authorization.
  provisional,
}

/// Provider-neutral push payload.
final class PushMessage {
  /// Creates a normalized push message.
  const PushMessage({
    this.id,
    this.data = const <String, String>{},
    this.title,
    this.body,
    this.clickUri,
  });

  /// Stable message id from the server or vendor.
  final String? id;

  /// String data map.
  final Map<String, String> data;

  /// Notification title when present.
  final String? title;

  /// Notification body when present.
  final String? body;

  /// Validated click / deep-link URI when present.
  final Uri? clickUri;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushMessage &&
          id == other.id &&
          title == other.title &&
          body == other.body &&
          clickUri == other.clickUri &&
          _mapEquals(data, other.data);

  @override
  int get hashCode =>
      Object.hash(id, title, body, clickUri, Object.hashAll(data.entries));
}

bool _mapEquals(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final MapEntry<String, String> entry in a.entries) {
    if (b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

/// Store version lookup result. Returned only when a store version is present.
final class StoreVersionInfo {
  /// Creates a store lookup result.
  const StoreVersionInfo({
    required this.storeVersion,
    required this.installedVersion,
    this.listingUrl,
    this.releaseNotes = '',
    this.isCriticalUpdate = false,
    this.minAppVersion,
  });

  /// Host-configured listing URL (AppGallery) or Play/App Store URL.
  final Uri? listingUrl;

  /// Version published on the store.
  final Version storeVersion;

  /// Currently installed version.
  final Version installedVersion;

  /// Store release notes when provided.
  final String releaseNotes;

  /// Whether the store marked the update as compulsory.
  final bool isCriticalUpdate;

  /// Minimum supported version when provided.
  final Version? minAppVersion;
}
