import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/store_update_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/src/main/kotlin/com/hmh/multi_store_push_update/StoreUpdateApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.hmh.multi_store_push_update'),
    dartPackageName: 'multi_store_push_update',
  ),
)
class StoreUpdateInfo {
  StoreUpdateInfo({
    required this.versionName,
    this.newFeatures,
    required this.isCompulsoryUpdate,
  });

  String versionName;
  String? newFeatures;
  bool isCompulsoryUpdate;
}

@HostApi()
abstract class StoreUpdateHostApi {
  @asyncCallback
  StoreUpdateInfo? checkForUpdate();
}
