import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'multi_store_push_update_platform_interface.dart';

/// An implementation of [MultiStorePushUpdatePlatform] that uses method channels.
class MethodChannelMultiStorePushUpdate extends MultiStorePushUpdatePlatform {
  /// The method channel used to interact with the host platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('multi_store_push_update');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
