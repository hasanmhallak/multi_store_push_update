import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'multi_store_push_update_method_channel.dart';

abstract class MultiStorePushUpdatePlatform extends PlatformInterface {
  /// Constructs a MultiStorePushUpdatePlatform.
  MultiStorePushUpdatePlatform() : super(token: _token);

  static final Object _token = Object();

  static MultiStorePushUpdatePlatform _instance = MethodChannelMultiStorePushUpdate();

  /// The default instance of [MultiStorePushUpdatePlatform] to use.
  ///
  /// Defaults to [MethodChannelMultiStorePushUpdate].
  static MultiStorePushUpdatePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MultiStorePushUpdatePlatform] when
  /// they register themselves.
  static set instance(MultiStorePushUpdatePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
