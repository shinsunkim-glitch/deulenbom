import 'package:web/web.dart' as web;

String? getLocalStorageItemImpl(String key) {
  return web.window.localStorage.getItem(key);
}

void setLocalStorageItemImpl(String key, String value) {
  web.window.localStorage.setItem(key, value);
}
