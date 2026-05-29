import 'local_storage_bridge_stub.dart'
    if (dart.library.html) 'local_storage_bridge_web.dart';

String? getLocalStorageItem(String key) => getLocalStorageItemImpl(key);

void setLocalStorageItem(String key, String value) =>
    setLocalStorageItemImpl(key, value);
