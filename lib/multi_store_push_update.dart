
import 'multi_store_push_update_platform_interface.dart';

class MultiStorePushUpdate {
  Future<String?> getPlatformVersion() {
    return MultiStorePushUpdatePlatform.instance.getPlatformVersion();
  }
}
