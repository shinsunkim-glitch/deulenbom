import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

String? getSenderDeviceIdForNotificationImpl() {
  final localStorageValue = web.window.getProperty('localStorage'.toJS);
  final localStorage = localStorageValue as JSObject?;
  if (localStorage == null || localStorage.isNull || localStorage.isUndefined) {
    return null;
  }

  final value = localStorage.getProperty('device_id'.toJS);
  if (value == null || value.isNull || value.isUndefined) return null;

  return value is JSString ? value.toDart : null;
}
