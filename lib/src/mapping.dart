import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/models.dart';
import 'package:version/version.dart';

/// Parses click / deep-link fields from a data map.
Uri? parseClickUri(Map<String, String> data) {
  final String? raw = data['click'] ?? data['deeplink'] ?? data['link'];
  if (raw == null || raw.trim().isEmpty) {
    return null;
  }
  return Uri.tryParse(raw.trim());
}

/// Maps a native Pigeon message into the public [PushMessage].
PushMessage pushMessageFromNative(NativePushMessage message) {
  final Map<String, String> data = Map<String, String>.unmodifiable(
    message.data ?? const <String, String>{},
  );
  final String? id = _nonEmpty(message.id) ?? data['id'] ?? data['messageId'];
  final String? click = _nonEmpty(message.clickUri);
  return PushMessage(
    id: id,
    data: data,
    title: _nonEmpty(message.title),
    body: _nonEmpty(message.body),
    clickUri:
        parseClickUri(data) ?? (click == null ? null : Uri.tryParse(click)),
  );
}

/// Parses a store version string without throwing.
Version? tryParseVersion(String? raw) {
  if (raw == null) {
    return null;
  }
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  try {
    return Version.parse(trimmed);
  } on FormatException {
    final Match? match = RegExp(r'^(\d+)(?:\.(\d+))?(?:\.(\d+))?')
        .firstMatch(trimmed);
    if (match == null) {
      return null;
    }
    return Version(
      int.parse(match.group(1)!),
      int.parse(match.group(2) ?? '0'),
      int.parse(match.group(3) ?? '0'),
    );
  }
}

/// Maps a native store payload into [StoreVersionInfo], or null when unusable.
StoreVersionInfo? storeVersionFromNative({
  required NativeStoreUpdateInfo info,
  required Version installedVersion,
  Uri? listingUrl,
}) {
  final Version? storeVersion = tryParseVersion(info.versionName);
  if (storeVersion == null) {
    return null;
  }
  return StoreVersionInfo(
    listingUrl: listingUrl,
    storeVersion: storeVersion,
    installedVersion: installedVersion,
    releaseNotes: info.releaseNotes ?? '',
    isCriticalUpdate: info.isCriticalUpdate ?? false,
  );
}

String? _nonEmpty(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  return value;
}
